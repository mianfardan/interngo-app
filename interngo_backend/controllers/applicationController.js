const db = require('../config/db');
const { v4: uuidv4 } = require('uuid');
 
// POST /api/applications — seeker applies
const applyInternship = (req, res) => {
  const { internship_id, internship_title, company,
          applicant_name, applicant_email, applicant_role } = req.body;
  const id = uuidv4();
  const applicant_id = req.user.id;
  db.query(
    'INSERT INTO applications (id,internship_id,internship_title,company,applicant_id,applicant_name,applicant_email,applicant_role)'
    + ' VALUES (?,?,?,?,?,?,?,?)',
    [id, internship_id, internship_title, company,
     applicant_id, applicant_name, applicant_email, applicant_role||"Student"],
    (err) => {
      if (err) {
        if (err.code === 'ER_DUP_ENTRY')
          return res.status(409).json({ error: 'Already applied' });
        return res.status(500).json({ error: err.message });
      }
      // Increment applicants_count
      db.query('UPDATE internships SET applicants_count = applicants_count + 1 WHERE id = ?',
               [internship_id]);
      res.status(201).json({ message: 'Applied successfully', applicationId: id });
    }
  );
};
 
// GET /api/applications/my  — seeker sees their own applications
const getMyApplications = (req, res) => {
  db.query('SELECT * FROM applications WHERE applicant_id = ? ORDER BY applied_date DESC',
    [req.user.id], (err, rows) => {
      if (err) return res.status(500).json({ error: err.message });
      res.json(rows);
    });
};
 
// GET /api/applications/provider  — provider sees all applications to their listings
const getProviderApplications = (req, res) => {
  const sql = `SELECT a.* FROM applications a
    INNER JOIN internships i ON i.id = a.internship_id
    WHERE i.provider_id = ?
    ORDER BY a.applied_date DESC`;
  db.query(sql, [req.user.id], (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(rows);
  });
};
 
// PATCH /api/applications/:id/status  — provider updates status
const updateApplicationStatus = (req, res) => {
  const { status } = req.body;
  const valid = ['pending','reviewed','shortlisted','accepted','rejected'];
  if (!valid.includes(status)) return res.status(400).json({ error: 'Invalid status' });
  db.query('UPDATE applications SET status = ? WHERE id = ?',
    [status, req.params.id],
    (err) => { if (err) return res.status(500).json({ error: err.message });
               res.json({ message: 'Status updated' }); }
  );
};
 
module.exports = { applyInternship, getMyApplications, getProviderApplications, updateApplicationStatus };
