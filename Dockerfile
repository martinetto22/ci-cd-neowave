FROM node:18-alpine3.18

ENV VITE_API_GRAPHQL="https://neowave.app/graphql"
ENV VITE_WS_GRAPHQL="wss://neowave.app/graphql"
ENV NODE_ENV="production"

RUN apk update --no-cache

ARG CODEARTIFACT_AUTH_TOKEN

WORKDIR /app

RUN printf "registry=https://public-artifacts-548305448673.d.codeartifact.eu-west-2.amazonaws.com/npm/backend-repository///n//public-artifacts-548305448673.d.codeartifact.eu-west-2.amazonaws.com/npm/backend-repository//:_authToken=%s" "${CODEARTIFACT_AUTH_TOKEN}" > .npmrc

RUN apk add --no-cache redis
RUN npm install -g pnpm

RUN mkdir client server

COPY server/package.json ./server/
COPY server/pnpm-lock.yaml ./server/

WORKDIR /app/server

RUN pnpm install
# RUN pnpm config set registry https://public-artifacts-548305448673.d.codeartifact.eu-west-2.amazonaws.com/npm/backend-repository//

COPY server/ .
RUN pnpm run build

WORKDIR /app/server/build/
RUN mkdir client

WORKDIR /app/client
COPY client/package.json client/pnpm-lock.yaml ./
COPY client/package.json ./

RUN pnpm install

COPY client/ .
RUN pnpm vite build

RUN cp dist -r ../server/build/client/dist

WORKDIR /app
EXPOSE 3000

WORKDIR /app/server
CMD ["pnpm", "start"]