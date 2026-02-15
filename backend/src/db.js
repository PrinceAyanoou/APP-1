const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const dbFile = path.join(__dirname, '..', 'dev.db');
const db = new sqlite3.Database(dbFile);

function run(sql, params = []) {
  return new Promise((resolve, reject) => {
    db.run(sql, params, function (err) {
      if (err) return reject(err);
      resolve({ lastID: this.lastID, changes: this.changes });
    });
  });
}

function get(sql, params = []) {
  return new Promise((resolve, reject) => {
    db.get(sql, params, (err, row) => {
      if (err) return reject(err);
      resolve(row);
    });
  });
}

function all(sql, params = []) {
  return new Promise((resolve, reject) => {
    db.all(sql, params, (err, rows) => {
      if (err) return reject(err);
      resolve(rows);
    });
  });
}

async function init() {
  await run(`CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'USER',
    createdAt TEXT DEFAULT (datetime('now'))
  );`);

  await run(`CREATE TABLE IF NOT EXISTS profiles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    userId INTEGER UNIQUE,
    firstName TEXT,
    lastName TEXT,
    phone TEXT,
    academic TEXT,
    institution TEXT,
    professional TEXT,
    experience TEXT,
    updatedAt TEXT DEFAULT (datetime('now')),
    FOREIGN KEY(userId) REFERENCES users(id) ON DELETE CASCADE
  );`);

  await run(`CREATE TABLE IF NOT EXISTS applications (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    type TEXT NOT NULL,
    message TEXT,
    status TEXT NOT NULL DEFAULT 'PENDING',
    applicantId INTEGER NOT NULL,
    createdAt TEXT DEFAULT (datetime('now')),
    FOREIGN KEY(applicantId) REFERENCES users(id) ON DELETE CASCADE
  );`);
}

init().catch(err => { console.error('DB init error', err); process.exit(1); });

module.exports = {
  db,
  async getUserByEmail(email) {
    return await get('SELECT * FROM users WHERE email = ?', [email]);
  },
  async createUser(email, password, role = 'USER') {
    const info = await run('INSERT INTO users (email,password,role) VALUES (?,?,?)', [email, password, role]);
    return await get('SELECT * FROM users WHERE id = ?', [info.lastID]);
  },
  async getUserById(id) {
    return await get('SELECT * FROM users WHERE id = ?', [id]);
  },
  async getProfileByUserId(userId) {
    return await get('SELECT * FROM profiles WHERE userId = ?', [userId]);
  },
  async upsertProfile(userId, data) {
    const existing = await get('SELECT id FROM profiles WHERE userId = ?', [userId]);
    const fields = Object.keys(data || {});
    if (existing) {
      if (fields.length === 0) return await get('SELECT * FROM profiles WHERE userId = ?', [userId]);
      const sets = fields.map(f => `${f} = ?`).join(', ');
      await run(`UPDATE profiles SET ${sets}, updatedAt = datetime('now') WHERE userId = ?`, [...fields.map(f => data[f]), userId]);
      return await get('SELECT * FROM profiles WHERE userId = ?', [userId]);
    } else {
      if (fields.length === 0) {
        await run('INSERT INTO profiles (userId) VALUES (?)', [userId]);
      } else {
        const cols = fields.join(', ');
        const placeholders = fields.map(() => '?').join(', ');
        await run(`INSERT INTO profiles (userId, ${cols}) VALUES (?, ${placeholders})`, [userId, ...fields.map(f => data[f])]);
      }
      return await get('SELECT * FROM profiles WHERE userId = ?', [userId]);
    }
  },
  async createApplication(entry) {
    const info = await run('INSERT INTO applications (title,type,message,applicantId) VALUES (?,?,?,?)', [entry.title, entry.type, entry.message, entry.applicantId]);
    return await get('SELECT * FROM applications WHERE id = ?', [info.lastID]);
  },
  async getApplicationsForUser(userId) {
    return await all('SELECT * FROM applications WHERE applicantId = ? ORDER BY createdAt DESC', [userId]);
  },
  async getAllApplications() {
    return await all("SELECT a.*, u.email as applicantEmail FROM applications a JOIN users u ON a.applicantId = u.id ORDER BY a.createdAt DESC");
  },
  async updateApplicationStatus(id, status) {
    await run('UPDATE applications SET status = ? WHERE id = ?', [status, id]);
    return await get('SELECT * FROM applications WHERE id = ?', [id]);
  }
};
