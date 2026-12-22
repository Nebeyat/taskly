require("dotenv").config();
const fastify = require("fastify")({ logger: true });

fastify.register(require("@fastify/cors"), { origin: true });
fastify.register(require("@fastify/jwt"), { secret: process.env.JWT_SECRET });

fastify.decorate("authenticate", async (request, reply) => {
  try {
    await request.jwtVerify();
  } catch (err) {
    reply.code(401).send({ error: "Unauthorized" });
  }
});

fastify.get("/health", async () => ({ status: "ok" }));
fastify.register(require("./routes/auth"), { prefix: "/api/auth" });

fastify
  .listen({ port: process.env.PORT || 3000, host: "0.0.0.0" })
  .catch((err) => {
    fastify.log.error(err);
    process.exit(1);
  });
