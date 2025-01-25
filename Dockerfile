# Usa node 18 en Alpine
FROM node:18-alpine3.18

# Variables de entorno
ENV VITE_API_GRAPHQL="https://neowave.app/graphql"
ENV VITE_WS_GRAPHQL="wss://neowave.app/graphql"
ENV NODE_ENV="production"

# Argumento para el token CodeArtifact
ARG CODEARTIFACT_AUTH_TOKEN

# Actualizamos Alpine e instalamos redis-cli
RUN apk update --no-cache && \
    apk add --no-cache redis

# Creamos directorio de trabajo
WORKDIR /app

# Instalamos pnpm globalmente
RUN npm install -g pnpm

# Configuramos .npmrc para CodeArtifact
RUN printf "registry=https://public-artifacts-548305448673.d.codeartifact.eu-west-2.amazonaws.com/npm/backend-repository/\n\
always-auth=true\n\
//public-artifacts-548305448673.d.codeartifact.eu-west-2.amazonaws.com/npm/backend-repository/:_authToken=%s\n" \
"${CODEARTIFACT_AUTH_TOKEN}" > .npmrc

# Creamos carpetas para server y client
RUN mkdir client server

##############################
# 1. SECCIÓN: BUILD SERVIDOR
##############################
WORKDIR /app/server

# Copiamos los archivos de dependencias para aprovechar la caché de Docker
COPY server/package.json server/pnpm-lock.yaml ./

# Instalamos dependencias del servidor
RUN pnpm install

# Copiamos el resto del código del servidor y compilamos
COPY server/ .
RUN pnpm build

##############################
# 2. SECCIÓN: BUILD CLIENTE
##############################
WORKDIR /app/client

# Copiamos archivos de dependencias del cliente
COPY client/package.json client/pnpm-lock.yaml ./

# Instalamos dependencias del cliente
RUN pnpm install

# Copiamos el resto del código del cliente y construimos
COPY client/ .
RUN pnpm run build

# Copiamos el build del cliente al directorio del servidor
RUN cp -r dist ../server/build/client/dist

# Regresamos al servidor para arrancar la app
WORKDIR /app/server

# Exponemos el puerto que usa la app (ajusta si tu servidor usa otro)
EXPOSE 3000

# Comando de inicio del servidor
CMD ["pnpm", "start"]
