require('dotenv').config()
const express = require('express')
const cors = require('cors')
const bcrypt = require('bcryptjs')
const jwt = require('jsonwebtoken')
const db = require('./db')

const app = express()
app.use(cors())
app.use(express.json())

const JWT_SECRET = process.env.JWT_SECRET || 'devsecret'

function authMiddleware(req, res, next) {
  const header = req.headers.authorization
  if (!header) return res.status(401).json({ error: 'Unauthorized' })
  const token = header.replace('Bearer ', '')
  try {
    const payload = jwt.verify(token, JWT_SECRET)
    req.userId = payload.id
    req.role = payload.role
    next()
  } catch (err) {
    return res.status(401).json({ error: 'Invalid token' })
  }
}

function adminOnly(req, res, next) {
  if (req.role !== 'ADMIN') return res.status(403).json({ error: 'Forbidden' })
  next()
}

// Auth
app.post('/auth/register', async (req, res) => {
  const { email, password } = req.body
  if (!email || !password) return res.status(400).json({ error: 'Email + password required' })
  const existing = await db.getUserByEmail(email)
  if (existing) return res.status(400).json({ error: 'User exists' })
  const hashed = await bcrypt.hash(password, 10)
  const user = await db.createUser(email, hashed)
  const token = jwt.sign({ id: user.id, role: user.role }, JWT_SECRET)
  res.json({ token })
})

app.post('/auth/login', async (req, res) => {
  const { email, password } = req.body
  const user = await db.getUserByEmail(email)
  if (!user) return res.status(400).json({ error: 'Invalid credentials' })
  const ok = await bcrypt.compare(password, user.password)
  if (!ok) return res.status(400).json({ error: 'Invalid credentials' })
  const token = jwt.sign({ id: user.id, role: user.role }, JWT_SECRET)
  res.json({ token, role: user.role })
})

// Profile
app.get('/profile', authMiddleware, async (req, res) => {
  const profile = await db.getProfileByUserId(req.userId)
  res.json(profile || null)
})

app.put('/profile', authMiddleware, async (req, res) => {
  const data = req.body
  const updated = await db.upsertProfile(req.userId, data)
  res.json(updated)
})

function profileCompleteness(profile) {
  if (!profile) return 0
  const fields = ['firstName','lastName','phone','academic','institution','professional','experience']
  const filled = fields.filter(f => profile[f]).length
  return Math.round((filled / fields.length) * 100)
}

// Applications
app.post('/applications', authMiddleware, async (req, res) => {
  const { title, type, message } = req.body
  const profile = await db.getProfileByUserId(req.userId)
  const percent = profileCompleteness(profile)
  if (percent < 100) return res.status(400).json({ error: 'Profil incomplet — 100% requis' })
  const appEntry = await db.createApplication({ title, type, message, applicantId: req.userId })
  res.json(appEntry)
})

app.get('/applications', authMiddleware, async (req, res) => {
  if (req.role === 'ADMIN') {
    const all = await db.getAllApplications()
    return res.json(all)
  }
  const mine = await db.getApplicationsForUser(req.userId)
  res.json(mine)
})

app.patch('/applications/:id/decision', authMiddleware, adminOnly, async (req, res) => {
  const id = Number(req.params.id)
  const { status } = req.body // APPROVED or REJECTED
  if (!['APPROVED','REJECTED'].includes(status)) return res.status(400).json({ error: 'Invalid status' })
  const updated = await db.updateApplicationStatus(id, status)
  res.json(updated)
})

// Start server
const port = process.env.PORT || 3000
app.listen(port, () => {
  console.log(`Backend running on http://localhost:${port}`)
})
