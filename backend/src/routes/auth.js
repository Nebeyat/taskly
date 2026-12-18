const bcrypt = require('bcryptjs');
const db = require('../db');

module.exports = async function (fastify) {
  const registerSchema = {
    body: {
      type: 'object',
      required: ['email', 'password'],
      properties: {
        name: { type: 'string', maxLength: 100 },
        email: { type: 'string', format: 'email' },
        password: { type: 'string', minLength: 6, maxLength: 72 },
      },
    },
  };

  const loginSchema = {
    body: {
      type: 'object',
      required: ['email', 'password'],
      properties: {
        email: { type: 'string' },
        password: { type: 'string' },
      },
    },
  };

  // POST /api/auth/register
  fastify.post('/register', { schema: registerSchema }, async (request, reply) => {
    const { name, password } = request.body;
    const email = request.body.email.trim().toLowerCase();

    const existing = db.prepare('SELECT id FROM users WHERE email = ?').get(email);
    if (existing) {
      return reply.code(409).send({ error: 'Email already registered' });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const info = db
      .prepare('INSERT INTO users (name, email, password_hash) VALUES (?, ?, ?)')
      .run(name || null, email, passwordHash);

    const user = { id: Number(info.lastInsertRowid), name: name || null, email };
    const token = fastify.jwt.sign({ id: user.id, email: user.email }, { expiresIn: '7d' });
    return reply.code(201).send({ token, user });
  });

  // POST /api/auth/login
  fastify.post('/login', { schema: loginSchema }, async (request, reply) => {
    const email = request.body.email.trim().toLowerCase();
    const { password } = request.body;

    const row = db
      .prepare('SELECT id, name, email, password_hash FROM users WHERE email = ?')
      .get(email);

    const ok = row && (await bcrypt.compare(password, row.password_hash));
    if (!ok) {
      return reply.code(401).send({ error: 'Invalid email or password' });
    }

    const token = fastify.jwt.sign({ id: row.id, email: row.email }, { expiresIn: '7d' });
    return { token, user: { id: row.id, name: row.name, email: row.email } };
  });

  // GET /api/auth/me (protected)
  fastify.get('/me', { preHandler: [fastify.authenticate] }, async (request) => {
    const user = db
      .prepare('SELECT id, name, email FROM users WHERE id = ?')
      .get(request.user.id);
    return { user };
  });
};