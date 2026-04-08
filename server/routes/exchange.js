// server/routes/exchange.js — Routes d'échange de points
const router = require('express').Router();
const db     = require('../db');
const auth   = require('../middleware/auth');

const TIERS = [
  { name: 'Bronze',  pts: 1000000,   euro: 10   },
  { name: 'Argent',  pts: 20000000,  euro: 100  },
  { name: 'Or',      pts: 50000000,  euro: 300  },
  { name: 'Diamant', pts: 200000000, euro: 1500 },
];

// ─── GET /api/exchange/tiers ─────────────────────────────────
// Liste des paliers disponibles avec progression du joueur
router.get('/tiers', auth, async (req, res) => {
  try {
    const [rows] = await db.query('SELECT score FROM users WHERE id = ?', [req.user.id]);
    const pts = rows[0]?.score || 0;

    const tiersWithProgress = TIERS.map(t => ({
      ...t,
      progress: Math.min(100, Math.round((pts / t.pts) * 100)),
      available: pts >= t.pts,
      remaining: Math.max(0, t.pts - pts),
    }));

    res.json({ currentPoints: pts, tiers: tiersWithProgress });
  } catch (err) {
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

// ─── POST /api/exchange/request ──────────────────────────────
// Soumettre une demande d'échange
router.post('/request', auth, async (req, res) => {
  const { tier_name } = req.body;

  const tier = TIERS.find(t => t.name === tier_name);
  if (!tier) return res.status(400).json({ error: 'Palier invalide.' });

  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    // Vérifier le solde
    const [rows] = await conn.query('SELECT score FROM users WHERE id = ? FOR UPDATE', [req.user.id]);
    const currentScore = rows[0]?.score || 0;

    if (currentScore < tier.pts) {
      await conn.rollback();
      return res.status(400).json({ error: `Points insuffisants. Vous avez ${currentScore} pts, il faut ${tier.pts} pts.` });
    }

    // Débiter les points
    await conn.query('UPDATE users SET score = score - ? WHERE id = ?', [tier.pts, req.user.id]);

    // Créer la demande d'échange
    const [result] = await conn.query(
      `INSERT INTO exchange_requests (user_id, tier_name, points_used, euro_amount, status)
       VALUES (?, ?, ?, ?, 'pending')`,
      [req.user.id, tier.name, tier.pts, tier.euro]
    );

    const [updated] = await conn.query('SELECT score FROM users WHERE id = ?', [req.user.id]);

    await conn.commit();

    res.json({
      message: `✅ Demande d'échange ${tier.name} enregistrée ! Vous recevrez ${tier.euro}€ sous 5-10 jours.`,
      request_id: result.insertId,
      new_score: updated[0].score,
      euro_amount: tier.euro,
    });
  } catch (err) {
    await conn.rollback();
    console.error('Erreur exchange:', err);
    res.status(500).json({ error: 'Erreur lors de la demande d\'échange.' });
  } finally {
    conn.release();
  }
});

// ─── GET /api/exchange/history ───────────────────────────────
// Historique des échanges du joueur
router.get('/history', auth, async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT tier_name, points_used, euro_amount, status, created_at
       FROM exchange_requests
       WHERE user_id = ?
       ORDER BY created_at DESC`,
      [req.user.id]
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: 'Erreur serveur.' });
  }
});

module.exports = router;
