require('dotenv').config();
const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');

const app = express();
app.use(cors());
app.use(express.json({ limit: '10mb' }));

const pool = mysql.createPool({
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'smart_picklers_db',
  waitForConnections: true,
  connectionLimit: 10
});

app.get('/api/health', async (req, res) => {
  await pool.query('SELECT 1');
  res.json({ ok: true, service: 'smart-picklers-api' });
});

app.get('/api/state', async (req, res) => {
  const [courts] = await pool.query('SELECT * FROM courts ORDER BY id ASC');
  const [teams] = await pool.query('SELECT * FROM teams ORDER BY id ASC');
  const [fixtures] = await pool.query('SELECT * FROM fixtures ORDER BY match_num ASC, id ASC');
  const [logs] = await pool.query('SELECT * FROM match_logs ORDER BY id DESC LIMIT 200');
  const [flyers] = await pool.query('SELECT * FROM flyer_locations ORDER BY id ASC');
  res.json({ courts, teams, fixtures, logs, flyers });
});

app.post('/api/auth/login', async (req, res) => {
  const { username, password, role } = req.body || {};
  const [rows] = await pool.query(
    'SELECT id, username, full_name, role, rating FROM users WHERE username = ? AND password_hash = ? AND role = ? LIMIT 1',
    [username, password, role]
  );
  if (!rows.length) return res.status(401).json({ error: 'Invalid credentials' });
  res.json({ user: rows[0] });
});

app.post('/api/register/user', async (req, res) => {
  const { username, password, full_name, phone } = req.body || {};
  const [r] = await pool.query(
    'INSERT INTO users (username, password_hash, full_name, phone, role) VALUES (?, ?, ?, ?, ?)',
    [username, password, full_name, phone || null, 'user']
  );
  res.status(201).json({ id: r.insertId, username, full_name, role: 'user' });
});

app.post('/api/teams', async (req, res) => {
  const d = req.body || {};
  const [r] = await pool.query(
    `INSERT INTO teams (name, group_name, player1_name, player1_phone, player2_name, player2_phone, team_phone, logo_url, p1_pic_url, p2_pic_url)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [d.name, d.group_name || 'Group 1', d.player1_name, d.player1_phone || null, d.player2_name || 'Partner', d.player2_phone || null, d.team_phone, d.logo_url || null, d.p1_pic_url || null, d.p2_pic_url || null]
  );
  res.status(201).json({ id: r.insertId });
});

app.patch('/api/fixtures/:id/score', async (req, res) => {
  const id = Number(req.params.id);
  const d = req.body || {};
  await pool.query(
    `UPDATE fixtures SET score_a=?, score_b=?, status=?, winner_id=?, serving_team=?, server_num=?, serve_side=?, team_a_right=?, team_b_right=? WHERE id=?`,
    [d.score_a, d.score_b, d.status, d.winner_id || null, d.serving_team, d.server_num, d.serve_side, d.team_a_right, d.team_b_right, id]
  );
  if (d.log_text) {
    await pool.query('INSERT INTO match_logs (fixture_id, event_time, event_text) VALUES (?, ?, ?)', [id, d.event_time || new Date().toLocaleTimeString(), d.log_text]);
  }
  res.json({ ok: true });
});

const port = Number(process.env.PORT || 4000);
app.listen(port, () => console.log('Smart Picklers API listening on', port));
