 FROM node:22-alpine AS builder
 WORKDIR /app
 COPY package*.json ./
 RUN npm install
 COPY . .
 RUN npm run build
 RUN npm run generate

 # Runtime stage
 FROM node:22-alpine
 WORKDIR /app
 COPY --from=builder /app/dist ./dist
 COPY package*.json ./
 COPY prisma ./prisma
 RUN npm install --only=production
 ENV NODE_ENV=production
 CMD ["sh", "-c", "npx prisma migrate deploy && node --experimental-specifier-resolution=node dist/app.js"]