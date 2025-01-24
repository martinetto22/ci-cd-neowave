# Utiliza una imagen base oficial de Node.js. Puedes elegir la versión específica de Node que necesites.
FROM node:18-alpine3.18

ENV VITE_API_GRAPHQL="https://neowave.app/graphql"
ENV VITE_WS_GRAPHQL="wss://neowave.app/graphql"
ENV NODE_ENV="production"

RUN apk update --no-cache

# Argumento de construcción para el token de CodeArtifact
ARG CODEARTIFACT_AUTH_TOKEN

# Establece el directorio de trabajo dentro del contenedor
WORKDIR /app

# Configura Yarn para usar AWS CodeArtifact usando el archivo .yarnrc.yml
RUN printf "npmRegistries:\n  \"https://public-artifacts-548305448673.d.codeartifact.eu-west-2.amazonaws.com/npm/backend-repository/\":\n    npmAlwaysAuth: true\n    npmAuthToken: \"%s\"\nnpmRegistryServer: \"https://public-artifacts-548305448673.d.codeartifact.eu-west-2.amazonaws.com/npm/backend-repository/\"\n" "${CODEARTIFACT_AUTH_TOKEN}" > .yarnrc.yml

# Instala redis-cli usando apk
RUN apk add --no-cache redis

RUN mkdir client server

# Copia el archivo package.json y yarn.lock en el directorio de trabajo actual (/app)
COPY server/package.json ./server/

# COPY server/package.json server/yarn.lock ./server/

WORKDIR /app/server

RUN npm install -g pnpm
RUN pnpm config set registry https://registry.npmjs.org

# Instala las dependencias del servidor
RUN pnpm install

# Copia el resto de los archivos del servidor y construye el proyecto
COPY server/ .
RUN pnpm build

# Configura el cliente
WORKDIR /app/client

# Copia el archivo de dependencias del cliente
COPY client/package.json ./

# Instala las dependencias del cliente
RUN pnpm install

# Copia el resto de los archivos del cliente y construye el proyecto
COPY client/ .
RUN pnpm run build

# Copia los archivos construidos del cliente al servidor
RUN cp -r dist /app/server/build/client/dist

# Cambia al directorio raíz del servidor
WORKDIR /app/server

# Expone el puerto que la aplicación utiliza
EXPOSE 3000

# Comando para iniciar la aplicación
CMD ["pnpm", "start"]
