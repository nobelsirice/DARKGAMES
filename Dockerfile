# prends une image officielle NodeJS version 18 comme base
FROM node:18

# Définition du  dossier de travail dans le conteneur
# app est un dossiier de travail dans docker et non sur l'ordinateur
# ce qui signifie que tout ce qui sera fait dans le conteneur se passera dans le dossier /app
# on choisi donc le le dossier dans lequel le code va vivre dans le conteneur 
WORKDIR /app

# Copie des fichiers package.json et package-lock.json
COPY package*.json ./

# Installation des dépendances NodeJS
RUN npm install

# Copie de tout le code de l' application dans le conteneur (donc tout le projet)
COPY . .

# Exposition du port sur lequel  l'application écoute
# c'est le port sur lequel l'application s'execute 
EXPOSE 3000 

# commande que docker va executer une fois le conteneur demarré 
CMD ["node", "server/index.js"]



