#FROM node:18-alpine3.18
FROM node:23-alpine


ENV VITE_API_GRAPHQL="https://neowave.app/graphql"
ENV VITE_WS_GRAPHQL="wss://neowave.app/graphql"
ENV VITE_SERVER_URL="https://neowave.app"
ENV VITE_PLATFORM_URL="https://neowave.app/platform"
ENV VITE_GA4_TRACKING_ID="G-337JPMF97M"
ENV VITE_AMPLITUDE_TRACKING_ID="c7ff85b7b8fdbeebe1536a7df93b4fba"

RUN apk update --no-cache
WORKDIR /app


RUN apk add --no-cache redis
RUN npm install -g pnpm@9.15.2

WORKDIR /app/server

COPY server/package.json server/pnpm-lock.yaml ./
RUN NODE_ENV=development pnpm install --prod false
COPY server/ .
RUN pnpm run build

RUN mkdir -p build/client/dist

WORKDIR /app/client

COPY client/package.json client/pnpm-lock.yaml ./
RUN NODE_ENV=development pnpm install --prod false --unsafe-perm
COPY client/ .
RUN pnpm exec vite build

RUN mkdir -p ../server/build/client/dist && \
    cp -r dist/* ../server/build/client/dist/

WORKDIR /app/server

ENV NODE_ENV=production
EXPOSE 3000
CMD ["pnpm", "start"]