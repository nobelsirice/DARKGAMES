// server/index.js — Point d'entrée principal du serveur Node.js
require('dotenv').config();
const express    = require('express');
const cors       = require('cors');
const path       = require('path');
const rateLimit  = require('express-rate-limit');

const authRoutes     = require('./routes/auth');
const gamesRoutes    = require('./routes/games');
const exchangeRoutes = require('./routes/exchange');

const app  = express();
const PORT = process.env.PORT || 3000;

// ─── MIDDLEWARES GLOBAUX ─────────────────────────────────────

app.use(cors({
  origin: '*',  // En production, remplacez par votre domaine
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Servir les fichiers statiques (le frontend)
app.use(express.static(path.join(__dirname, '..', 'public')));

// ─── RATE LIMITING ───────────────────────────────────────────

// Limite globale : 200 requêtes / 15 min par IP
app.use('/api/', rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 200,
  message: { error: 'Trop de requêtes. Réessayez dans quelques minutes.' },
}));

// Limite stricte pour login/register : 10 tentatives / 15 min
app.use('/api/auth/', rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 10,
  message: { error: 'Trop de tentatives de connexion. Attendez 15 minutes.' },
}));

// ─── ROUTES API ──────────────────────────────────────────────

app.use('/api/auth',     authRoutes);
app.use('/api/games',    gamesRoutes);
app.use('/api/exchange', exchangeRoutes);

// ─── ROUTE DE SANTÉ ──────────────────────────────────────────
app.get('/api/health', (req, res) => {
  res.json({
    status: 'ok',
    server: '🩸 Dark Games Backend',
    version: '1.0.0',
    time: new Date().toISOString(),
  });
});

// ─── TOUTES LES AUTRES ROUTES → INDEX.HTML ───────────────────
// (Single Page Application)
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, '..', 'public', 'index.html'));
});

// ─── GESTION D'ERREURS GLOBALE ───────────────────────────────
app.use((err, req, res, next) => {
  console.error('Erreur non gérée:', err.stack);
  res.status(500).json({ error: 'Erreur interne du serveur.' });
});

// ─── DÉMARRAGE ───────────────────────────────────────────────
app.listen(PORT, "0.0.0.0", () => {
  console.log('');
  console.log('  🩸 ================================= 🩸');
  console.log('     DARK GAMES — Serveur démarré');
  console.log('  🩸 ================================= 🩸');
  console.log('');
  console.log(`  🌐 URL :    http://localhost:${PORT}`);
  console.log(`  📡 API :    http://localhost:${PORT}/api`);
  console.log(`  💚 Santé :  http://localhost:${PORT}/api/health`);
  console.log('');
});
