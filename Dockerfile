# Utiliza una imagen base oficial de Node.js. Elige la versión que necesites.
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

# Copia el package.json y pnpm-lock.yaml (si existe) del servidor
COPY server/package.json ./server/
# Si tu proyecto usa pnpm-lock.yaml, descomenta la siguiente línea (asegúrate de copiar también ese archivo):
# COPY server/pnpm-lock.yaml ./server/

# Pasa al directorio del servidor
WORKDIR /app/server

ENV HUSKY=0
# Instala dependencias del servidor
RUN pnpm install --prod && pnpm cache clean

# Copia el resto de los archivos del servidor y construye el proyecto
COPY server/ .
RUN pnpm build

################
# Sección CLIENT
################

# Pasa al directorio del cliente
WORKDIR /app/client

# Copia el package.json y pnpm-lock.yaml (si existe) del cliente
COPY client/package.json ./
# COPY client/pnpm-lock.yaml ./

ENV HUSKY=0
# Instala dependencias del cliente
RUN pnpm install --prod && pnpm cache clean

# Copia el resto de los archivos del cliente y construye el proyecto
COPY client/ .
RUN pnpm run build

# Copia el build del cliente al servidor
RUN cp -r dist /app/server/build/client/dist

# Vuelve al directorio del servidor para iniciar la app
WORKDIR /app/server

# Expone el puerto (ajusta según lo requiera tu servidor)
EXPOSE 3000

# Comando por defecto para arrancar
CMD ["pnpm", "start"]
