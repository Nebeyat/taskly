const db = require('../db');

const toTask = (r) => ({
  id: r.id,
  title: r.title,
  category: r.category,
  dueDate: r.due_date,
  isCompleted: r.is_completed === 1,
});

function log(userId, message) {
  db.prepare('INSERT INTO activity (user_id, message) VALUES (?, ?)').run(userId, message);
}

module.exports = async function (fastify) {
  // Every route in this file requires a valid login token
  fastify.addHook('onRequest', async (request, reply) => {
    try {
      await request.jwtVerify();
    } catch (err) {
      return reply.code(401).send({ error: 'Unauthorized' });
    }
  });

  // GET /api/tasks
  fastify.get('/tasks', async (request) => {
    const rows = db
      .prepare('SELECT * FROM tasks WHERE user_id = ? ORDER BY id DESC')
      .all(request.user.id);
    return { tasks: rows.map(toTask) };
  });

  // POST /api/tasks
  fastify.post(
    '/tasks',
    {
      schema: {
        body: {
          type: 'object',
          required: ['title', 'dueDate'],
          properties: {
            title: { type: 'string', minLength: 1, maxLength: 200 },
            category: { type: 'string', maxLength: 50 },
            dueDate: { type: 'string' },
          },
        },
      },
    },
    async (request, reply) => {
      const userId = request.user.id;
      const { title, category, dueDate } = request.body;
      const info = db
        .prepare('INSERT INTO tasks (user_id, title, category, due_date) VALUES (?, ?, ?, ?)')
        .run(userId, title.trim(), category || 'Work', dueDate);
      const row = db.prepare('SELECT * FROM tasks WHERE id = ?').get(Number(info.lastInsertRowid));
      log(userId, `Created "${row.title}"`);
      return reply.code(201).send({ task: toTask(row) });
    }
  );

  // PATCH /api/tasks/:id   (mark done / reopen)
  fastify.patch(
    '/tasks/:id',
    {
      schema: {
        body: {
          type: 'object',
          required: ['isCompleted'],
          properties: { isCompleted: { type: 'boolean' } },
        },
      },
    },
    async (request, reply) => {
      const userId = request.user.id;
      const id = Number(request.params.id);
      const row = db.prepare('SELECT * FROM tasks WHERE id = ? AND user_id = ?').get(id, userId);
      if (!row) return reply.code(404).send({ error: 'Task not found' });

      const done = request.body.isCompleted ? 1 : 0;
      db.prepare('UPDATE tasks SET is_completed = ? WHERE id = ?').run(done, id);
      log(userId, `${done ? 'Completed' : 'Reopened'} "${row.title}"`);
      return { task: toTask({ ...row, is_completed: done }) };
    }
  );

  // DELETE /api/tasks/:id
  fastify.delete('/tasks/:id', async (request, reply) => {
    const userId = request.user.id;
    const id = Number(request.params.id);
    const row = db.prepare('SELECT * FROM tasks WHERE id = ? AND user_id = ?').get(id, userId);
    if (!row) return reply.code(404).send({ error: 'Task not found' });

    db.prepare('DELETE FROM tasks WHERE id = ?').run(id);
    log(userId, `Deleted "${row.title}"`);
    return { ok: true };
  });

  // GET /api/history
  fastify.get('/history', async (request) => {
    const rows = db
      .prepare('SELECT message FROM activity WHERE user_id = ? ORDER BY id DESC LIMIT 50')
      .all(request.user.id);
    return { history: rows.map((r) => r.message) };
  });
};