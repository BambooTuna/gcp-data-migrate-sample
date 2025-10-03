# このDockerfileはこれが置かれている場所ではなく、ルートからビルドすることを想定しています。
FROM node:22.12.0-alpine as core
ARG APP_NAME=migrate

WORKDIR /usr/src/app
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY packages/prisma/package.json ./packages/prisma/
RUN npm install -g corepack@latest && corepack enable && corepack prepare pnpm@10.14.0 --activate && pnpm install --frozen-lockfile
COPY packages/prisma ./packages/prisma
RUN pnpm migrate:generate

FROM core as base
COPY packages/${APP_NAME}/package.json ./packages/${APP_NAME}/
RUN pnpm --filter @bak/${APP_NAME} install --frozen-lockfile

FROM base as production
WORKDIR /usr/src/app

RUN npm install -g tsx
COPY packages/${APP_NAME} ./packages/${APP_NAME}

ENV NODE_ENV=production
WORKDIR /usr/src/app/packages/${APP_NAME}

CMD ["pnpm", "start"]
