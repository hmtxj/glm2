FROM node:20-bookworm-slim AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci

FROM node:20-bookworm-slim
WORKDIR /app
ENV PORT=8787
ENV NODE_ENV=production
COPY --from=deps /app/node_modules ./node_modules
COPY package*.json tsconfig.json wrangler.container.toml ./
COPY src ./src
RUN mkdir -p /app/data
EXPOSE 8787
CMD ["sh", "-c", "if [ -z \"$SIGN_SECRET\" ] || [ -z \"$ADMIN_KEY\" ]; then echo 'SIGN_SECRET and ADMIN_KEY are required'; exit 1; fi; printf 'SIGN_SECRET=%s\\nADMIN_KEY=%s\\n' \"$SIGN_SECRET\" \"$ADMIN_KEY\" > .dev.vars; ./node_modules/.bin/wrangler dev --config wrangler.container.toml --local --ip 0.0.0.0 --port ${PORT:-8787} --persist-to /app/data/wrangler"]
