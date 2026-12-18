cat > src/db.js << 'EOF'
const path = require('path');

const file = path.join(__dirname, '..', 'taskly.db');
let db;

try {
  const { DatabaseSync } = require('node:sqlite');
  db = new DatabaseSync(file);
} catch (e) {
  const Database = require('better-sqlite3');
  db = new Database(file);
}

db.exec(`
  CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT,
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP
  )
`);

module.exports = db;
EOF