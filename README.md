# 🩸 DARK GAMES — Guide d'installation Node.js + MySQL

## Structure du projet

```
darkgames/
├── package.json
├── .env.example          ← Renommer en .env
├── server/
│   ├── index.js          ← Point d'entrée Node.js
│   ├── db.js             ← Connexion MySQL
│   ├── middleware/
│   │   └── auth.js       ← Vérification JWT
│   └── routes/
│       ├── auth.js       ← POST /api/auth/login|register
│       ├── games.js      ← GET/POST /api/games/...
│       └── exchange.js   ← GET/POST /api/exchange/...
└── public/
    └── index.html        ← Frontend complet (SPA)
```

---

## 🚀 INSTALLATION PAS À PAS

### 1. Prérequis

- Node.js v18+ installé → https://nodejs.org
- XAMPP lancé (Apache + MySQL)
- Base de données `pendule` créée et tables initialisées (voir database_pendule.sql)

---

### 2. Cloner / copier le projet

Placez le dossier `darkgames/` où vous voulez, par exemple :
```
C:\Users\VotreNom\darkgames\
```

---

### 3. Installer les dépendances Node.js

```bash
cd darkgames
npm install
```

Cela installe : express, mysql2, bcryptjs, jsonwebtoken, cors, dotenv, express-rate-limit

---

### 4. Configurer l'environnement

```bash
# Copier le fichier exemple
copy .env.example .env        # Windows
cp .env.example .env          # Mac/Linux

# Ouvrir .env et remplir :
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=           # Vide si XAMPP par défaut
DB_NAME=pendule
JWT_SECRET=votre_secret_ultra_fort_ici
PORT=3000
```

---

### 5. Lancer le serveur

```bash
# Mode normal
npm start

# Mode développement (redémarrage auto)
npm run dev
```

Vous devriez voir :
```
  🩸 ================================= 🩸
     DARK GAMES — Serveur démarré
  🩸 ================================= 🩸

  🌐 URL :    http://localhost:3000
  📡 API :    http://localhost:3000/api
  💚 Santé :  http://localhost:3000/api/health
  ✅ MySQL connecté à la base "pendule"
```

---

### 6. Ouvrir l'application

Ouvrez votre navigateur sur :
```
http://localhost:3000
```

---

## 📡 ENDPOINTS API

### Authentification
| Méthode | Route | Description |
|---------|-------|-------------|
| POST | /api/auth/register | Créer un compte |
| POST | /api/auth/login | Se connecter |
| GET  | /api/auth/me | Profil utilisateur (JWT requis) |

### Jeux
| Méthode | Route | Description |
|---------|-------|-------------|
| GET | /api/games/words?categorie=horreur | Mots du pendu |
| GET | /api/games/sudoku?difficulty=medium | Grille Sudoku |
| GET | /api/games/crossword | Puzzle mots croisés |
| POST | /api/games/score | Enregistrer un résultat (JWT) |
| GET | /api/games/leaderboard | Classement top 10 |
| GET | /api/games/history | Historique du joueur (JWT) |

### Échanges
| Méthode | Route | Description |
|---------|-------|-------------|
| GET | /api/exchange/tiers | Paliers avec progression |
| POST | /api/exchange/request | Demander un échange (JWT) |
| GET | /api/exchange/history | Historique échanges (JWT) |

---

## 🔐 Authentification JWT

Le frontend stocke le token dans `localStorage` sous la clé `dg_token`.

Chaque requête protégée envoie :
```
Authorization: Bearer <token>
```

---

## 🛠️ Dépannage

**❌ Erreur connexion MySQL**
- Vérifiez que XAMPP MySQL est démarré
- Vérifiez DB_USER, DB_PASSWORD dans .env
- Vérifiez que la base `pendule` existe

**❌ Port déjà utilisé**
- Changez PORT=3001 dans .env

**❌ Token invalide**
- Videz le localStorage du navigateur
- Reconnectez-vous

**❌ CORS Error**
- Normal en développement local
- Le serveur accepte toutes les origines par défaut
