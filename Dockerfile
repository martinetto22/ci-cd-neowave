FROM node:18-alpine3.18

ENV VITE_API_GRAPHQL="https://neowave.app/graphql"
ENV VITE_WS_GRAPHQL="wss://neowave.app/graphql"

ENV NODE_ENV=development

RUN apk update --no-cache

ARG CODEARTIFACT_AUTH_TOKEN

WORKDIR /app

RUN apk add --no-cache redis
RUN npm install -g pnpm

RUN mkdir client server

COPY server/package.json server/pnpm-lock.yaml ./server/
WORKDIR /app/server

RUN pnpm install --prod false

ENV NODE_ENV=production

COPY server/ .
RUN pnpm run build

WORKDIR /app/server/build/
RUN mkdir client

WORKDIR /app/client
COPY client/package.json client/pnpm-lock.yaml ./

RUN pnpm install
COPY client/ .
RUN pnpm vite build

RUN cp dist -r ../server/build/client/dist

WORKDIR /app
EXPOSE 3000

WORKDIR /app/server
CMD ["pnpm", "start"]