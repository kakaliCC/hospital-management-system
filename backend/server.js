// Minimal Express + MySQL API for the Hospital Management System
// Run: npm install && node server.js
import express from 'express';
import mysql from 'mysql2/promise';
import cors from 'cors';
import 'dotenv/config';

const app = express();
app.use(cors());
app.use(express.json());

const pool = await mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || process.env.DB_PASS || '',
  database: process.env.DB_NAME || 'hospital_db',
  waitForConnections: true,
  connectionLimit: 10,
  connectTimeout: 5000,
});

const wrap = fn => (req, res) => fn(req, res).catch(e => {
  res.status(500).json({
    error: e.message || e.code || 'Database request failed',
    code: e.code,
    errno: e.errno,
  });
});

app.get('/', (_req, res) => {
  res.json({
    ok: true,
    service: 'Hospital Management System API',
    endpoints: [
      '/api/patients',
      '/api/doctors',
      '/api/appointments',
      '/api/billing',
    ],
  });
});

app.get('/api/health', wrap(async (_req, res) => {
  await pool.query('SELECT 1');
  res.json({ ok: true, database: 'connected' });
}));

// Patients
app.get('/api/patients', wrap(async (_q, r) => {
  const [rows] = await pool.query('SELECT * FROM patients WHERE is_deleted=0');
  r.json(rows);
}));
app.post('/api/patients', wrap(async (q, r) => {
  const f = q.body;
  const [x] = await pool.query('INSERT INTO patients SET ?', [f]);
  r.json({ patient_id: x.insertId });
}));
app.delete('/api/patients/:id', wrap(async (q, r) => {
  await pool.query('UPDATE patients SET is_deleted=1 WHERE patient_id=?', [q.params.id]);
  r.json({ ok: true });
}));

// Doctors
app.get('/api/doctors', wrap(async (_q, r) => {
  const [rows] = await pool.query('SELECT * FROM doctors WHERE is_deleted=0');
  r.json(rows);
}));

// Appointments
app.get('/api/appointments', wrap(async (_q, r) => {
  const [rows] = await pool.query(`
    SELECT a.*, p.full_name AS patient_name, d.doctor_name
    FROM appointments a
    JOIN patients p ON p.patient_id=a.patient_id
    JOIN doctors  d ON d.doctor_id =a.doctor_id
    WHERE a.is_deleted=0`);
  r.json(rows);
}));

// Diagnostics
app.get('/api/diagnostics', wrap(async (_q, r) => {
  const [rows] = await pool.query(`
    SELECT dg.*, p.full_name AS patient_name, doc.doctor_name
    FROM diagnostics dg
    JOIN patients p ON p.patient_id=dg.patient_id
    JOIN doctors doc ON doc.doctor_id=dg.doctor_id
    WHERE dg.is_deleted=0
    ORDER BY dg.diagnosis_date DESC, dg.diagnosis_id DESC`);
  r.json(rows);
}));
app.post('/api/diagnostics', wrap(async (q, r) => {
  const f = q.body;
  const [x] = await pool.query('INSERT INTO diagnostics SET ?', [f]);
  r.json({ diagnosis_id: x.insertId });
}));

// Billing
app.get('/api/billing', wrap(async (_q, r) => {
  const [rows] = await pool.query('SELECT * FROM billing WHERE is_deleted=0');
  r.json(rows);
}));

const port = process.env.PORT || 4000;
app.listen(port, () => console.log('HMS API on :' + port));
