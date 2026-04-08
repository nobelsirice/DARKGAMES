// server/routes/games.js — Routes des jeux
const router = require('express').Router();
const db     = require('../db');
const auth   = require('../middleware/auth');

// ─── GET /api/games/words?categorie=horreur ─────────────────
// Récupère les mots du pendu depuis la BDD
router.get('/words', async (req, res) => {
  try {
    const { categorie } = req.query;
    let query = 'SELECT id, word, categorie, emoji, hint FROM words';
    const params = [];
    if (categorie && categorie !== 'all') {
      query += ' WHERE categorie = ?';
      params.push(categorie);
    }
    query += ' ORDER BY RAND() LIMIT 50';
    const [rows] = await db.query(query, params);
    res.json(rows);
  } catch (err) {
    console.error('Erreur words:', err);
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ─── GET /api/games/sudoku ───────────────────────────────────
// Récupère une grille Sudoku aléatoire
router.get('/sudoku', async (req, res) => {
  try {
    const { difficulty } = req.query;
    let query = 'SELECT * FROM sudoku_grids';
    const params = [];
    if (difficulty) {
      query += ' WHERE difficulty = ?';
      params.push(difficulty);
    }
    query += ' ORDER BY RAND() LIMIT 1';
    const [rows] = await db.query(query, params);
    if (rows.length === 0) return res.status(404).json({ error: 'Aucune grille trouvée.' });
    res.json(rows[0]);
  } catch (err) {
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ─── GET /api/games/crossword ─────────────────────────────────
// Récupère un puzzle mots croisés aléatoire
router.get('/crossword', async (req, res) => {
  try {
    const [rows] = await db.query('SELECT * FROM crossword_puzzles ORDER BY RAND() LIMIT 1');
    if (rows.length === 0) return res.status(404).json({ error: 'Aucun puzzle trouvé.' });
    res.json(rows[0]);
  } catch (err) {
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ─── POST /api/games/score ───────────────────────────────────
// Enregistre le résultat d'une partie et met à jour le score
router.post('/score', auth, async (req, res) => {
  const { game_type, won, points_earned, duration_sec, word_played } = req.body;

  if (!game_type) {
    return res.status(400).json({ error: 'game_type requis.' });
  }

  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    // 1. Enregistrer la session de jeu
    await conn.query(
      `INSERT INTO game_sessions (user_id, game_type, won, points_earned, duration_sec, word_played)
       VALUES (?, ?, ?, ?, ?, ?)`,
      [req.user.id, game_type, won ? 1 : 0, points_earned || 0, duration_sec || 0, word_played || null]
    );

    // 2. Mettre à jour le score du joueur
    await conn.query(
      `UPDATE users
       SET score = score + ?,
           wins  = wins  + ?,
           games = games + 1
       WHERE id = ?`,
      [points_earned || 0, won ? 1 : 0, req.user.id]
    );

    // 3. Récupérer le nouveau solde
    const [rows] = await conn.query(
      'SELECT score, wins, games FROM users WHERE id = ?',
      [req.user.id]
    );

    await conn.commit();

    res.json({
      message: won ? '🎉 Victoire enregistrée !' : '💀 Défaite enregistrée.',
      score:   rows[0].score,
      wins:    rows[0].wins,
      games:   rows[0].games
    });
  } catch (err) {
    await conn.rollback();
    console.error('Erreur score:', err);
    res.status(500).json({ error: 'Erreur enregistrement du score.' });
  } finally {
    conn.release();
  }
});

// ─── GET /api/games/leaderboard ─────────────────────────────
// Classement des 10 meilleurs joueurs
router.get('/leaderboard', async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT username, avatar, score, wins, games
       FROM users
       ORDER BY score DESC
       LIMIT 10`
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ─── GET /api/games/history ──────────────────────────────────
// Historique des parties du joueur connecté
router.get('/history', auth, async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT game_type, won, points_earned, duration_sec, word_played, created_at
       FROM game_sessions
       WHERE user_id = ?
       ORDER BY created_at DESC
       LIMIT 20`,
      [req.user.id]
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

module.exports = router;
