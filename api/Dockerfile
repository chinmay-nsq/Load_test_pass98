# The Pass98 backend under pm2, for local load tests. Built from ../backend (see docker-compose.yml);
# Dockerfile.dockerignore keeps node_modules, .env and other local files out of the image.
FROM node:22-bookworm-slim
WORKDIR /app
RUN npm install -g pm2@5 --no-audit --no-fund
COPY package.json package-lock.json prisma.config.ts ./
COPY prisma ./prisma
# postinstall runs prisma generate, so the schema has to be here first.
RUN npm ci --no-audit --no-fund
COPY . .
# ecosystem.config.cjs is mounted at run time from loadtest/api.
CMD ["pm2-runtime", "ecosystem.config.cjs"]
