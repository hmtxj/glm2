FROM node:20-alpine AS deps
WORKDIR /app
COPY package*.json ./
RUN if [ -f package-lock.json ]; then npm ci; else npm install; fi

FROM node:20-alpine
WORKDIR /app
ENV PORT=8787
COPY --from=deps /app/node_modules ./node_modules
COPY package*.json tsconfig.json wrangler.container.toml ./
COPY src ./src
RUN mkdir -p /app/data
EXPOSE 8787
CMD ["sh", "-c", "printf 'SIGN_SECRET=%s\\nADMIN_KEY=%s\\n' \"${SIGN_SECRET:?SIGN_SECRET is required}\" \"${ADMIN_KEY:?ADMIN_KEY is required}\" > .dev.vars && npx wrangler dev --config wrangler.container.toml --local --ip 0.0.0.0 --port ${PORT:-8787} --persist-to /app/data/wrangler"]
