const db = require('../config/db');
const { v4: uuidv4 } = require('uuid');
 
// GET /api/internships  — list all active, non-draft internships
const getInternships = (req, res) => {
  const { category, search } = req.query;
  let sql = `SELECT i.*,
    GROUP_CONCAT(DISTINCT s.skill ORDER BY s.skill SEPARATOR ',') AS skills,
    GROUP_CONCAT(DISTINCT r.requirement ORDER BY r.sort_order SEPARATOR '|||') AS requirements
    FROM internships i
    LEFT JOIN internship_skills s ON s.internship_id = i.id
    LEFT JOIN internship_requirements r ON r.internship_id = i.id
    WHERE i.is_active = 1 AND i.is_draft = 0`;
  const params = [];
  if (category && category !== 'All') { sql += ' AND i.category = ?'; params.push(category); }
  if (search) { sql += ' AND (i.title LIKE ? OR i.company LIKE ?)';
    params.push(`%${search}%`, `%${search}%`); }
  sql += ' GROUP BY i.id ORDER BY i.posted_date DESC';
  db.query(sql, params, (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    const result = rows.map(r => ({
      ...r,
      skills: r.skills ? r.skills.split(',') : [],
      requirements: r.requirements ? r.requirements.split('|||') : [],
    }));
    res.json(result);
  });
};
 
// GET /api/internships/:id
const getInternshipById = (req, res) => {
  const sql = `SELECT i.*,
    GROUP_CONCAT(DISTINCT s.skill ORDER BY s.skill SEPARATOR ',') AS skills,
    GROUP_CONCAT(DISTINCT r.requirement ORDER BY r.sort_order SEPARATOR '|||') AS requirements
    FROM internships i
    LEFT JOIN internship_skills s ON s.internship_id = i.id
    LEFT JOIN internship_requirements r ON r.internship_id = i.id
    WHERE i.id = ? GROUP BY i.id`;
  db.query(sql, [req.params.id], (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    if (!rows.length) return res.status(404).json({ error: "Not found" });
    const r = rows[0];
    res.json({
      ...r,
      skills: r.skills ? r.skills.split(',') : [],
      requirements: r.requirements ? r.requirements.split('|||') : [],
    });
  });
};
 
// POST /api/internships  (provider only)
const createInternship = (req, res) => {
  const { title, company, company_initials, location, duration,
          salary_label, description, category, type, is_remote,
          is_draft, skills, requirements, deadline } = req.body;
  const id = uuidv4();
  const provider_id = req.user.id;
  db.query(
        'INSERT INTO internships (id,provider_id,title,company,company_initials,location,duration,salary_label,description,category,type,is_remote,is_draft,deadline)'
    + ' VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)',
    [id, provider_id, title, company, company_initials||"", location,
     duration, salary_label, description, category, type||"Full-time",
     is_remote?1:0, is_draft?1:0, deadline||null],
    (err) => {
      if (err) return res.status(500).json({ error: err.message });
      // Insert skills
      if (skills && skills.length) {
        const skillVals = skills.map(s => [id, s]);
        db.query('INSERT INTO internship_skills (internship_id, skill) VALUES ?', [skillVals]);
      }
      // Insert requirements
      if (requirements && requirements.length) {
        const reqVals = requirements.map((r, i) => [id, r, i]);
        db.query('INSERT INTO internship_requirements (internship_id, requirement, sort_order) VALUES ?', [reqVals]);
      }
      res.status(201).json({ message: 'Internship created', internshipId: id });
    }
  );
};
 
// DELETE /api/internships/:id
const deleteInternship = (req, res) => {
  db.query('DELETE FROM internships WHERE id = ? AND provider_id = ?',
    [req.params.id, req.user.id],
    (err) => { if (err) return res.status(500).json({ error: err.message });
               res.json({ message: 'Deleted' }); }
  );
};
 

// GET /api/internships/my-listings — list all internships created by the authenticated provider
const getProviderInternships = (req, res) => {
  const sql = `SELECT i.*,
    GROUP_CONCAT(DISTINCT s.skill ORDER BY s.skill SEPARATOR ',') AS skills,
    GROUP_CONCAT(DISTINCT r.requirement ORDER BY r.sort_order SEPARATOR '|||') AS requirements
    FROM internships i
    LEFT JOIN internship_skills s ON s.internship_id = i.id
    LEFT JOIN internship_requirements r ON r.internship_id = i.id
    WHERE i.provider_id = ?
    GROUP BY i.id 
    ORDER BY i.posted_date DESC`;

  db.query(sql, [req.user.id], (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    const result = rows.map(r => ({
      ...r,
      skills: r.skills ? r.skills.split(',') : [],
      requirements: r.requirements ? r.requirements.split('|||') : [],
    }));
    res.json(result);
  });
};

// Update your module.exports at the bottom to include it:
module.exports = { 
  getInternships, 
  getInternshipById, 
  createInternship, 
  deleteInternship, 
  getProviderInternships // <-- Add this
};