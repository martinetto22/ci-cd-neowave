# Utiliza una imagen base oficial de Node.js. Puedes elegir la versión específica de Node que necesites.
FROM node:18-alpine

# Argumento de construcción para el token de CodeArtifact
ARG CODEARTIFACT_AUTH_TOKEN

# Establece el directorio de trabajo dentro del contenedor
WORKDIR /app

# Crea un archivo .yarnrc para configurar Yarn para usar AWS CodeArtifact
#RUN echo "registry \"https://public-artifacts-548305448673.d.codeartifact.eu-west-2.amazonaws.com/npm/backend-repository/\"" > .yarnrc && \
#    echo "//public-artifacts-548305448673.d.codeartifact.eu-west-2.amazonaws.com/npm/backend-repository/:_authToken=\"${CODEARTIFACT_AUTH_TOKEN}\"" >> .yarnrc && \
#    echo "always-auth true" >> .yarnrc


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
#ENV VITE_API_URL="https://stg.neowave.app"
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

# Añadir wait-for-it.sh al contenedor
#ADD https://raw.githubusercontent.com/vishnubob/wait-for-it/master/wait-for-it.sh /usr/local/bin/wait-for-it

# Modificar el script para usar sh en lugar de bash
#RUN sed -i '1s/.*/#!\/bin\/sh/' /usr/local/bin/wait-for-it

# Hacer el script ejecutable
#RUN chmod +x /usr/local/bin/wait-for-it


CMD ["yarn", "start"]
