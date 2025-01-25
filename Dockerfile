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

# Copia el package.json del servidor
COPY server/package.json ./server/

# Pasa al directorio del servidor
WORKDIR /app/server

# Elimina el script prepare que usa Husky
RUN npm pkg delete scripts.prepare

# Instala dependencias del servidor (sin --prod para incluir Husky si fuera necesario)
RUN pnpm install && pnpm cache clean

# Copia y construye el proyecto del servidor
COPY server/ .
RUN pnpm build

################
# Sección CLIENT
################

# Pasa al directorio del cliente
WORKDIR /app/client

# Copia el package.json del cliente
COPY client/package.json ./

# Elimina el script prepare que usa Husky
RUN npm pkg delete scripts.prepare

# Instala dependencias del cliente
RUN pnpm install && pnpm cache clean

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