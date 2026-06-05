const db   = require('../config/db');
const bcrypt = require('bcrypt');
const jwt  = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
 
// POST /api/auth/register
const register = (req, res) => {
  const { name, email, password, role, university, company } = req.body;
  if (!name || !email || !password || !role)
    return res.status(400).json({ error: 'Missing required fields' });
 
  bcrypt.hash(password, 10, (err, hash) => {
    if (err) return res.status(500).json({ error: 'Hash failed' });
    const id = uuidv4();
    db.query(
      'INSERT INTO users (id,name,email,password_hash,role,university,company)'
      + ' VALUES (?,?,?,?,?,?,?)',
      [id, name, email, hash, role, university||null, company||null],
      (err2, result) => {
        if (err2) return res.status(500).json({ error: err2.message });
        res.status(201).json({ message: 'User registered', userId: id });
      }
    );
  });
};
 
// POST /api/auth/login
const login = (req, res) => {
  const { email, password } = req.body;
  db.query('SELECT * FROM users WHERE email = ?', [email], (err, rows) => {
    if (err) return res.status(500).json({ error: err.message });
    if (!rows.length) return res.status(401).json({ error: 'Invalid credentials' });
    const user = rows[0];
    bcrypt.compare(password, user.password_hash, (err2, match) => {
      if (!match) return res.status(401).json({ error: 'Invalid credentials' });
      const token = jwt.sign(
        { id: user.id, role: user.role },
        process.env.JWT_SECRET,
        { expiresIn: '7d' }
      );
      const { password_hash, ...safeUser } = user;
      res.json({ token, user: safeUser });
    });
  });
};
 
module.exports = { register, login };
