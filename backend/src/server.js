
const fastify = require('fastify')({
  logger: true
});

fastify.get('/', async (request, reply) => {
  return {
    message: 'Welcome to Taskly Backend!'
  };
});

const start = async () => {
  try {
    await fastify.listen({
      port: 3000,
      host: '0.0.0.0'
    });

    console.log('Taskly backend is running!');
  } catch (error) {
    fastify.log.error(error);
    process.exit(1);
  }
};

start();
