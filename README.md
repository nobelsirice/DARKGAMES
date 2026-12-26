# Dark Games — L’Arène des Maudits

Dark Games est une application web qui réunit trois jeux dans un univers d’horreur : le pendu, le sudoku et les mots croisés. Avec un compte, on peut retrouver ses anciennes parties, suivre son score et voir sa place dans le classement.

J’ai utilisé Node.js et Express pour servir l’interface et gérer l’API. Les mots du pendu, les grilles, les comptes et les résultats des parties sont stockés dans MySQL.

## Lancer le projet en local

Il faut Node.js 18 ou une version plus récente, ainsi qu’un serveur MySQL. J’ai utilisé XAMPP pour lancer MySQL pendant le développement.

### 1. Récupérer le projet

```bash
git clone https://github.com/nobelsirice/darkgames.git
cd darkgames
npm install
```

### 2. Préparer la base de données

Démarrez MySQL, puis créez une base vide nommée `pendule`. Dans phpMyAdmin, sélectionnez cette base, ouvrez l’onglet **Importer** et choisissez le fichier [`base_de_donnee.sql`](./base_de_donnee.sql). Il contient les tables et les premières données de jeu.

### 3. Configurer la connexion

À la racine du projet, adaptez le fichier `.env` à votre installation. Renseignez vos identifiants MySQL et remplacez la valeur de `JWT_SECRET` par une clé aléatoire propre à votre installation.

```dotenv
DB_HOST=localhost
DB_PORT=3306
DB_USER=votre_utilisateur_mysql
DB_PASSWORD=votre_mot_de_passe_mysql
DB_NAME=pendule
JWT_SECRET=remplacez_par_une_cle_aleatoire
PORT=3000
```

### 4. Démarrer le jeu

```bash
npm start
```

Ouvrez [http://localhost:3000](http://localhost:3000) dans votre navigateur. Pour travailler sur le serveur avec un redémarrage automatique après chaque modification, utilisez `npm run dev`.

## Se repérer dans le dépôt

| Emplacement | Contenu |
| --- | --- |
| `public/` | Interface des jeux |
| `server/index.js` | Démarrage du serveur Express |
| `server/db.js` | Connexion à MySQL |
| `server/routes/` | Routes des comptes, des jeux et des échanges |
| `base_de_donnee.sql` | Tables et données de départ |
| `Dockerfile` | Construction de l’image de l’application |
| `mysql-*.yaml` et `nodejs-*.yaml` | Configuration Kubernetes de MySQL et de l’application |

## Routes de l’API

| Méthode | Route | Fonction | Connexion requise |
| --- | --- | --- | --- |
| POST | `/api/auth/register` | Créer un compte | Non |
| POST | `/api/auth/login` | Se connecter | Non |
| GET | `/api/auth/me` | Consulter son profil | Oui |
| GET | `/api/games/words?categorie=horreur` | Charger les mots du pendu pour une catégorie | Non |
| GET | `/api/games/sudoku?difficulty=medium` | Charger une grille de sudoku de difficulté moyenne | Non |
| GET | `/api/games/crossword` | Charger une grille de mots croisés | Non |
| POST | `/api/games/score` | Enregistrer le résultat d’une partie | Oui |
| GET | `/api/games/leaderboard` | Consulter le top 10 | Non |
| GET | `/api/games/history` | Retrouver ses parties | Oui |
| GET | `/api/exchange/tiers` | Voir les paliers d’échange et sa progression | Oui |
| POST | `/api/exchange/request` | Demander un échange | Oui |
| GET | `/api/exchange/history` | Retrouver ses demandes d’échange | Oui |

Pour tester une route protégée, connectez-vous via `/api/auth/login`, puis envoyez le jeton reçu dans l’en-tête `Authorization` au format `Bearer <token>`.

## En cas de problème au démarrage

- **La page s’ouvre, mais les jeux ne chargent pas.** Vérifiez dans le terminal que le serveur a bien établi la connexion à MySQL. Vérifiez aussi que le fichier SQL a été importé dans la base `pendule`.
- **Le port 3000 est déjà utilisé.** Modifiez `PORT` dans `.env`, redémarrez le serveur et ouvrez l’adresse correspondant au nouveau port.
