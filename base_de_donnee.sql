-- ============================================================
-- 🩸 DARK GAMES — REQUÊTES SQL COMPLÈTES
-- Base de données : pendule | Serveur : XAMPP / MySQL
-- ============================================================

-- ============================================================
-- ÉTAPE 1 : CREER ET SÉLECTIONNER LA BASE DE DONNÉES
-- ============================================================
	/*CREATE DATABASE pendule;
	USE pendule;
*/
-- ============================================================
-- ÉTAPE 2 : MODIFIER LA TABLE EXISTANTE "words"
-- Ajouter les colonnes manquantes (categorie, emoji, hint)
-- ============================================================
CREATE TABLE words (
  id INT PRIMARY KEY AUTO_INCREMENT,
  word VARCHAR(100)
);
 ALTER TABLE words
  ADD COLUMN categorie VARCHAR(50) NOT NULL DEFAULT 'general' AFTER word,
  ADD COLUMN emoji VARCHAR(10) DEFAULT '❓' AFTER categorie,
  ADD COLUMN hint TEXT DEFAULT NULL AFTER emoji;

-- ============================================================
-- ÉTAPE 3 : INSÉRER LES MOTS POUR LE JEU DU PENDU
-- ============================================================

INSERT INTO words (word, categorie, emoji, hint) VALUES
-- Animaux
('ELEPHANT','animaux','🐘','Grand mammifère à trompe'),
('GIRAFE','animaux','🦒','Animal au très long cou'),
('CROCODILE','animaux','🐊','Reptile des marécages'),
('PAPILLON','animaux','🦋','Insecte aux ailes colorées'),
('KANGOUROU','animaux','🦘','Marsupial bondissant australien'),
('DAUPHIN','animaux','🐬','Mammifère marin intelligent'),
('GORILLE','animaux','🦍','Grand singe africain'),
('FLAMANT','animaux','🦩','Oiseau rose aux longues pattes'),
('PINGOUINROYAL','animaux','🐧','Oiseau polaire non-volant'),
('CHAMELEON','animaux','🦎','Reptile qui change de couleur'),

-- Horreur
('VAMPIRE','horreur','🧛','Boit le sang des vivants'),
('ZOMBIE','horreur','🧟','Mort-vivant affamé de cerveaux'),
('SORCIERE','horreur','🧙','Maîtresse des sorts et potions'),
('FANTOME','horreur','👻','Esprit sans corps visible'),
('CERCUEIL','horreur','⚰️','Dernière demeure du défunt'),
('SQUELETTE','horreur','💀','Reste osseux du corps humain'),
('MOMIE','horreur','🏺','Corps embaumé de l Egypte antique'),
('DEMON','horreur','👿','Créature des enfers maudite'),
('LOUPGAROU','horreur','🐺','Homme transformé par la pleine lune'),
('SORCIER','horreur','🔮','Maître de la magie noire'),

-- Nature
('VOLCAN','nature','🌋','Montagne qui crache du feu et lave'),
('TORNADE','nature','🌪️','Colonne de vent destructrice'),
('AVALANCHE','nature','⛰️','Masse de neige et glace en chute'),
('TSUNAMI','nature','🌊','Vague géante d\'origine sismique'),
('ECLIPSE','nature','🌑','Disparition apparente du soleil'),
('METEORE','nature','☄️','Roche venue de l\'espace'),
('FOUDRE','nature','⚡','Décharge électrique du ciel'),
('TEMPETE','nature','🌩️','Violente perturbation atmosphérique'),

-- Sciences
('BIOLOGIE','sciences','🧬','Science qui étudie le vivant'),
('MOLECULE','sciences','⚗️','Assemblage chimique d\'atomes'),
('TELESCOPE','sciences','🔭','Instrument pour observer les étoiles'),
('CHROMOSOME','sciences','🧫','Porteur de l\'information génétique'),
('NEUROLOGIE','sciences','🧠','Étude médicale du système nerveux'),
('ALGORITHME','sciences','💻','Suite d\'instructions logiques'),
('GRAVITATION','sciences','🌍','Force d\'attraction des masses'),
('RADIOACTIVITE','sciences','☢️','Émission de rayonnements ionisants');

-- ============================================================
-- ÉTAPE 4 : CRÉER LA TABLE "users" (joueurs)
-- ============================================================

CREATE TABLE IF NOT EXISTS users (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  username   VARCHAR(50)  NOT NULL UNIQUE,
  email      VARCHAR(100) NOT NULL UNIQUE,
  password   VARCHAR(255) NOT NULL,           -- Stocker le hash bcrypt côté PHP
  avatar     VARCHAR(10)  DEFAULT '💀',
  score      INT          DEFAULT 0,
  wins       INT          DEFAULT 0,
  games      INT          DEFAULT 0,
  created_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- ÉTAPE 5 : CRÉER LA TABLE "game_sessions" (historique des parties)
-- ============================================================

CREATE TABLE IF NOT EXISTS game_sessions (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  user_id    INT          NOT NULL,
  game_type  ENUM('pendu','sudoku','mots_croises') NOT NULL,
  won        TINYINT(1)   DEFAULT 0,
  points_earned INT       DEFAULT 0,
  duration_sec  INT       DEFAULT 0,
  word_played   VARCHAR(100) DEFAULT NULL,   -- Pour le pendu
  created_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- ÉTAPE 6 : CRÉER LA TABLE "sudoku_grids" (grilles Sudoku)
-- ============================================================

CREATE TABLE IF NOT EXISTS sudoku_grids (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  puzzle     CHAR(81)     NOT NULL,    -- 81 chiffres (0 = vide)
  solution   CHAR(81)     NOT NULL,    -- 81 chiffres solution
  difficulty ENUM('easy','medium','hard') DEFAULT 'medium',
  created_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insérer les grilles Sudoku
INSERT INTO sudoku_grids (puzzle, solution, difficulty) VALUES
('530070000600195000098000060800060003400803001700020006060000280000419005000080079',
 '534678912672195348198342567859761423426853791713924856961537284287419635345286179',
 'easy'),
('800000000003600000070090200060005030004807010090000400700010060030080007200006500',
 '812753649943682175675491283164925837527368491398174526751219368436587912289436754',
 'medium'),
('200070038000006070300040600008020700100000003007030800006080005080400000910060002',
 '256179438489236571371845629548621793192758364637493812763984215825417936914562287',
 'hard');

-- ============================================================
-- ÉTAPE 7 : CRÉER LA TABLE "crossword_puzzles" (mots croisés)
-- ============================================================

CREATE TABLE IF NOT EXISTS crossword_puzzles (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  title       VARCHAR(100) DEFAULT 'Grille mystère',
  grid_size   INT          DEFAULT 9,
  grid_data   JSON         NOT NULL,   -- La grille JSON
  words_data  JSON         NOT NULL,   -- Les mots et définitions JSON
  created_at  TIMESTAMP    DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- ÉTAPE 8 : CRÉER LA TABLE "exchange_requests" (demandes d'échange)
-- ============================================================

CREATE TABLE IF NOT EXISTS exchange_requests (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  user_id      INT          NOT NULL,
  tier_name    VARCHAR(50)  NOT NULL,
  points_used  INT          NOT NULL,
  euro_amount  DECIMAL(10,2) NOT NULL,
  status       ENUM('pending','processing','completed','rejected') DEFAULT 'pending',
  payment_info TEXT         DEFAULT NULL,   -- Info paiement chiffrée
  created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
  processed_at TIMESTAMP    NULL DEFAULT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- ÉTAPE 9 : INDEX POUR LES PERFORMANCES
-- ============================================================

CREATE INDEX idx_users_score      ON users(score DESC);
CREATE INDEX idx_users_username   ON users(username);
CREATE INDEX idx_sessions_user    ON game_sessions(user_id);
CREATE INDEX idx_sessions_type    ON game_sessions(game_type);
CREATE INDEX idx_words_categorie  ON words(categorie);
CREATE INDEX idx_exchange_user    ON exchange_requests(user_id);
CREATE INDEX idx_exchange_status  ON exchange_requests(status);

-- ============================================================
-- ÉTAPE 10 : VUES UTILES (facultatif mais recommandé)
-- ============================================================

-- Vue classement
CREATE OR REPLACE VIEW v_leaderboard AS
SELECT 
  u.id,
  u.username,
  u.avatar,
  u.score,
  u.wins,
  u.games,
  RANK() OVER (ORDER BY u.score DESC) AS `rank`
FROM users u
ORDER BY u.score DESC
LIMIT 100;

-- Vue statistiques par jeu
CREATE OR REPLACE VIEW v_game_stats AS
SELECT
  u.username,
  gs.game_type,
  COUNT(*)                AS total_games,
  SUM(gs.won)             AS total_wins,
  SUM(gs.points_earned)   AS total_points,
  AVG(gs.duration_sec)    AS avg_duration_sec
FROM game_sessions gs
JOIN users u ON u.id = gs.user_id
GROUP BY u.username, gs.game_type;

-- ============================================================
-- ÉTAPE 11 : DONNÉES DE TEST (facultatif)
-- ============================================================

-- Compte démo (password = demo123 hashé en bcrypt)
INSERT INTO users (username, email, password, avatar, score, wins, games) VALUES
('demo', 'demo@darkgames.fr', '$2y$10$examplehashhere', '🧛', 3200, 64, 80)
ON DUPLICATE KEY UPDATE score=3200;

-- ============================================================
-- VÉRIFICATION FINALE : Afficher les tables créées
-- ============================================================

SHOW TABLES;

/*
  ✅ RÉSUMÉ DES TABLES CRÉÉES / MODIFIÉES :
  ─────────────────────────────────────────
  1. words              → MODIFIÉE (ajout: categorie, emoji, hint)
  2. users              → CRÉÉE   (joueurs inscrits)
  3. game_sessions      → CRÉÉE   (historique des parties)
  4. sudoku_grids       → CRÉÉE   (grilles Sudoku)
  5. crossword_puzzles  → CRÉÉE   (puzzles mots croisés)
  6. exchange_requests  → CRÉÉE   (demandes d'échange points/argent)
  
  ✅ VUES CRÉÉES :
  ─────────────────
  - v_leaderboard  → Classement des joueurs
  - v_game_stats   → Statistiques par type de jeu
  
  ✅ TAUX D'ÉCHANGE :
  ─────────────────────
  -   1 000 000 pts = 10€    (Bronze)
  -  20 000 000 pts = 100€   (Argent)
  -  50 000 000 pts = 300€   (Or)
  - 200 000 000 pts = 1500€  (Diamant)
*/
