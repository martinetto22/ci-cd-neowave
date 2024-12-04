# Utiliza una imagen base oficial de Node.js. Puedes elegir la versión específica de Node que necesites.
FROM node:18-alpine3.18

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

RUN yarn install


COPY server/ .
RUN yarn build


WORKDIR /app/server/
RUN mkdir client

# Cambia al directorio del cliente, copia los archivos de configuración de dependencias y los instala
WORKDIR /app/client
ENV VITE_API_URL="https://pro.neowave.app/graphql"
ENV VITE_WS_GRAPHQL="wss://pro.neowave.app:3000/graphql"
ENV REDIS_PORT=6379
# COPY client/package.json client/yarn.lock ./
COPY client/package.json ./

RUN yarn install

# Copia el resto de los archivos del cliente y construye el proyecto
COPY client/ .
RUN yarn vite build

RUN cp dist -r ../server/client

# Vuelve al directorio raíz de /app
WORKDIR /app

# Expone el puerto que tu aplicación usará. Cambia "3000" por el puerto que tu app use.
EXPOSE 3000

WORKDIR server/ .

CMD ["yarn", "start"]
