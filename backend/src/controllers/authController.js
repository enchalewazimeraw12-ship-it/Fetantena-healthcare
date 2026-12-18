const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('../config/db');

const register = async (req, res) => {
  const {
    full_name, email, phone, password, role, sub_city,
    specialty, license_number, bio, experience_years,
  } = req.body;

  if (!full_name || !email || !phone || !password || !role) {
    return res.status(400).json({ message: 'Please provide all required fields.' });
  }
  if (!['patient', 'doctor', 'nurse'].includes(role)) {
    return res.status(400).json({ message: 'Role must be patient, doctor, or nurse.' });
  }
  if ((role === 'doctor' || role === 'nurse') && (!specialty || !license_number)) {
    return res.status(400).json({ message: 'Doctors and nurses must provide specialty and license_number.' });
  }

  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    const existing = await client.query(
      'SELECT id FROM users WHERE email = $1 OR phone = $2',
      [email.toLowerCase(), phone]
    );
    if (existing.rows.length > 0) {
      await client.query('ROLLBACK');
      return res.status(409).json({ message: 'Email or phone number already registered.' });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const userResult = await client.query(
      `INSERT INTO users (full_name, email, phone, password_hash, role, sub_city)
       VALUES ($1, $2, $3, $4, $5, $6)
       RETURNING id, full_name, email, phone, role, sub_city, created_at`,
      [full_name, email.toLowerCase(), phone, passwordHash, role, sub_city || null]
    );

    const newUser = userResult.rows[0];
    let professionalProfile = null;

    if (role === 'doctor' || role === 'nurse') {
      const licenseUrl = req.file ? `/uploads/${req.file.filename}` : null;
      const profResult = await client.query(
        `INSERT INTO professionals
         (user_id, profession_type, specialty, license_number, license_document_url, bio, experience_years)
         VALUES ($1, $2, $3, $4, $5, $6, $7)
         RETURNING id, profession_type, specialty, license_number, license_document_url, verification_status`,
        [newUser.id, role, specialty, license_number, licenseUrl, bio || null, Number(experience_years) || 0]
      );
      professionalProfile = profResult.rows[0];
    }

    await client.query('COMMIT');

    const token = jwt.sign({ id: newUser.id, role: newUser.role }, process.env.JWT_SECRET, { expiresIn: '7d' });
    res.status(201).json({ message: 'Registration successful!', token, user: newUser, professional: professionalProfile });
  } catch (err) {
    await client.query('ROLLBACK');
    res.status(500).json({ message: 'Server error', error: err.message });
  } finally {
    client.release();
  }
};

const login = async (req, res) => {
  const { email, identifier, password } = req.body;
  const loginId = (identifier || email || '').trim();

  if (!loginId || !password) {
    return res.status(400).json({ message: 'Please provide email/phone and password.' });
  }

  try {
    const userResult = await pool.query('SELECT * FROM users WHERE email = $1 OR phone = $2', [loginId.toLowerCase(), loginId]);
    if (userResult.rows.length === 0) {
      return res.status(401).json({ message: 'Invalid credentials.' });
    }

    const user = userResult.rows[0];
    const isMatch = await bcrypt.compare(password, user.password_hash);
    if (!isMatch) {
      return res.status(401).json({ message: 'Invalid credentials.' });
    }

    let professionalProfile = null;
    if (user.role === 'doctor' || user.role === 'nurse') {
      const profResult = await pool.query(
        'SELECT id, profession_type, specialty, license_number, verification_status, is_available FROM professionals WHERE user_id = $1',
        [user.id]
      );
      professionalProfile = profResult.rows[0] || null;
    }

    const token = jwt.sign({ id: user.id, role: user.role }, process.env.JWT_SECRET, { expiresIn: '7d' });
    res.json({
      message: 'Login successful!',
      token,
      user: { id: user.id, full_name: user.full_name, email: user.email, phone: user.phone, role: user.role, sub_city: user.sub_city },
      professional: professionalProfile,
    });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
};

const getMe = async (req, res) => {
  try {
    const userResult = await pool.query(
      'SELECT id, full_name, email, phone, role, sub_city, profile_image, created_at FROM users WHERE id = $1',
      [req.user.id]
    );
    if (userResult.rows.length === 0) return res.status(404).json({ message: 'User not found.' });

    const user = userResult.rows[0];
    let professional = null;
    if (user.role === 'doctor' || user.role === 'nurse') {
      const profResult = await pool.query('SELECT * FROM professionals WHERE user_id = $1', [user.id]);
      professional = profResult.rows[0] || null;
    }
    res.json({ user, professional });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
};

module.exports = { register, login, getMe };