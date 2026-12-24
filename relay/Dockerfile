# Bouwen vanuit de hoofdmap: docker build -f relay/Dockerfile -t verhalenrelay .
FROM node:22-alpine
WORKDIR /app/relay
COPY relay/package.json relay/package-lock.json ./
RUN npm ci --omit=dev
COPY relay/*.mjs ./
COPY Source/data/blocklist.txt /app/Source/data/blocklist.txt
COPY Source/images/i64 /app/Source/images/i64
USER node
EXPOSE 8787
CMD ["node", "server.mjs"]
