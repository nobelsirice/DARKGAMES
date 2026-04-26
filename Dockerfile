# prends une image officielle NodeJS version 18 comme base
FROM node:18

# Définition du dossier de travail dans le conteneur
WORKDIR /app

# Copie des fichiers package.json et package-lock.json
COPY package*.json ./

# Installation des dépendances NodeJS
RUN npm install

# Copie de tout le code de l'application dans le conteneur
COPY . .

# 🔥 COPIE DU FICHIER .env DANS L'IMAGE (ESSENTIEL)
COPY .env .env

# Exposition du port sur lequel l'application écoute
EXPOSE 3000

# Commande que Docker va exécuter une fois le conteneur démarré
CMD ["node", "server/index.js"]