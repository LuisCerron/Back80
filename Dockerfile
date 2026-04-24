# ========================================
# Dockerfile - Backend Node.js para Dokploy
# ========================================

# --- Etapa 1: Dependencias ---
FROM node:20-alpine AS deps
WORKDIR /app

# Copiamos solo los archivos de dependencias para aprovechar cache
COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

# --- Etapa 2: Runtime ---
FROM node:20-alpine AS runner
WORKDIR /app

# Variables de entorno por defecto (se pueden sobrescribir en Dokploy)
ENV NODE_ENV=production
ENV PORT=3000

# Copiamos dependencias instaladas desde la etapa anterior
COPY --from=deps /app/node_modules ./node_modules

# Copiamos el código fuente
COPY . .

# Exponemos el puerto (Dokploy lo mapea automáticamente)
EXPOSE ${PORT}

# Healthcheck para que Dokploy sepa cuando el contenedor está listo
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:${PORT}/health || exit 1

# Comando de inicio
CMD ["node", "server.js"]
