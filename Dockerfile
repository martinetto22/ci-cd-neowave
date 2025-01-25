# Utiliza una imagen base oficial de Node.js
FROM node:18-alpine3.18

# Variables de entorno
ENV VITE_API_GRAPHQL="https://neowave.app/graphql"
ENV VITE_WS_GRAPHQL="wss://neowave.app/graphql"
ENV NODE_ENV="production"

# Actualiza los repositorios de Alpine
RUN apk update --no-cache

# Argumento de construcción para el token de CodeArtifact
ARG CODEARTIFACT_AUTH_TOKEN

# Crea el directorio de trabajo de la app
WORKDIR /app

# Instala pnpm globalmente
RUN npm install -g pnpm

# Configura pnpm para usar AWS CodeArtifact
RUN printf "registry=https://public-artifacts-548305448673.d.codeartifact.eu-west-2.amazonaws.com/npm/backend-repository/\n\
always-auth=true\n\
//public-artifacts-548305448673.d.codeartifact.eu-west-2.amazonaws.com/npm/backend-repository/:_authToken=%s\n" \
"${CODEARTIFACT_AUTH_TOKEN}" > .npmrc

# Instala redis-cli
RUN apk add --no-cache redis

# Crea carpetas para server y client
RUN mkdir client server

################
# Sección SERVER
################

# Copia los archivos de dependencias del servidor
COPY server/package.json ./server/
COPY server/pnpm-lock.yaml ./server/

# Pasa al directorio del servidor
WORKDIR /app/server

# Instala dependencias (incluyendo devDependencies)
RUN NODE_ENV=development pnpm install && pnpm cache clean

# Copia y construye el proyecto del servidor
COPY server/ .
RUN pnpm build

################
# Sección CLIENT
################

# Pasa al directorio del cliente
WORKDIR /app/client

# Copia los archivos de dependencias del cliente
COPY client/package.json ./
COPY client/pnpm-lock.yaml ./

# Instala dependencias del cliente
RUN NODE_ENV=development pnpm install && pnpm cache clean

# Copia y construye el proyecto del cliente
COPY client/ .
RUN pnpm run build

# Copia el build del cliente al servidor
RUN cp -r dist /app/server/build/client/dist

# Vuelve al directorio del servidor para iniciar la app
WORKDIR /app/server

# Expone el puerto
EXPOSE 3000

# Comando por defecto para arrancar
CMD ["pnpm", "start"]