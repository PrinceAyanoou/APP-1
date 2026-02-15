const db = require('../src/db')
const bcrypt = require('bcryptjs')

async function main() {
  const hashed = await bcrypt.hash('jesuisleproprio', 10)
  const existing = await db.getUserByEmail('proprio@mail.com')
  if (!existing) {
    await db.createUser('proprio@mail.com', hashed, 'ADMIN')
    console.log('Admin créé : proprio@mail.com')
  } else {
    console.log('Admin déjà présent')
  }
}

main()
  .catch(e => { console.error(e); process.exit(1) })
