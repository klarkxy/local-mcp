FROM node:24-bookworm-slim

ENV NODE_ENV=production \
    HOME=/data/home \
    LOCALMCP_RUNTIME_DIR=/data/runtime \
    LOCAL_CONTROL_ROOTS=/data/workspace \
    DOTENV_CONFIG_PATH=/data/.env \
    PORT=30798 \
    HOST=0.0.0.0 \
    CONNECTION_MODE=tunnel \
    TUNNEL_MODE=local \
    ALLOW_WRITES=0 \
    ALLOW_SHELL=0 \
    ALLOW_UNSAFE_SHELL=0 \
    ALLOW_SCREENSHOT=0 \
    ALLOW_OPEN=0 \
    ALLOW_GUI=0 \
    ALLOW_APPLESCRIPT=0 \
    ALLOW_AGENTS=0

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts --no-audit --no-fund \
    && npm cache clean --force

# Apache-2.0 4(d): keep LICENSE and NOTICE in the image.
COPY LICENSE NOTICE ./
COPY src ./src

RUN mkdir -p /data/home /data/runtime /data/workspace \
    && chown -R node:node /data

USER node
WORKDIR /data/workspace

EXPOSE 30798

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD node -e "fetch('http://127.0.0.1:'+(process.env.PORT||'30798')+'/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

CMD ["node", "/app/src/server.js"]
