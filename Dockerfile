# Stage 1: Build
FROM node:22-slim AS builder
WORKDIR /usr/src/app
RUN npm install -g pnpm
RUN pnpm approve-builds --all
COPY package*.json pnpm-lock.yaml ./
RUN pnpm install
COPY . .
RUN pnpm run build

# Stage 2: Runtime
FROM node:22-slim
WORKDIR /usr/src/app
ENV NODE_ENV=production
ENV SMTP_RELAY_HOSTNAME=0.0.0.0
RUN npm install -g pnpm
RUN pnpm approve-builds --all
COPY package*.json pnpm-lock.yaml ./
RUN pnpm install --prod
COPY --from=builder /usr/src/app/dist ./dist
EXPOSE 25 587
CMD ["node", "dist/index.js"]
