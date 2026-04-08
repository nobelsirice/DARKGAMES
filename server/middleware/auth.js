// server/middleware/auth.js — Vérification JWT
const jwt = require('jsonwebtoken');

module.exports = function authMiddleware(req, res, next) {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // "Bearer <token>"

  if (!token) {
    return res.status(401).json({ error: 'Token manquant. Veuillez vous connecter.' });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'darkgames_secret');
    req.user = decoded; // { id, username, avatar }
    next();
  } catch (err) {
    return res.status(403).json({ error: 'Token invalide ou expiré. Reconnectez-vous.' });
  }
};
