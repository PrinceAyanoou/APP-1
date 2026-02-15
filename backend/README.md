# APP-1 — Backend (Express + Prisma + SQLite)

Quick start (Windows):

1. Install deps
   npm install

2. Générer client Prisma + migration + seed
   npx prisma generate
   npx prisma migrate dev --name init
   node prisma/seed.js

3. Démarrer en dev
   npm run dev

Env vars: see `.env` (DATABASE_URL, JWT_SECRET, PORT)

Default admin: `proprio@mail.com` / `jesuisleproprio` (seeded)

API highlights:
- POST /auth/register
- POST /auth/login
- GET/PUT /profile
- POST /applications (profile must be 100%)
- GET /applications
- PATCH /applications/:id/decision (admin only)
