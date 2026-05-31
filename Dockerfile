# Stage 1: Build
FROM node:22-slim as builder
WORKDIR /usr/src/app
COPY package*.json ./
RUN npm run install
COPY . .
RUN npm run build

# Stage 2: Runtime
FROM node:22-slim
WORKDIR /usr/src/app
ENV NODE_ENV=production
ENV SMTP_RELAY_HOSTNAME=0.0.0.0
COPY package*.json ./
RUN npm ci --omit=dev
COPY --from=builder /usr/src/app/dist ./dist
EXPOSE 25 587
CMD ["node", "dist/index.js"]
