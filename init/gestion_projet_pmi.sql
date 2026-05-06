-- Schéma PostgreSQL — Gestion de Projets PMI

CREATE TABLE IF NOT EXISTS utilisateurs (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE,
    role VARCHAR(50) DEFAULT 'membre'
);

CREATE TABLE IF NOT EXISTS projets (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(200) NOT NULL,
    description TEXT,
    phase_actuelle VARCHAR(50) DEFAULT 'initiation',
    statut VARCHAR(50) DEFAULT 'en_cours',
    chef_projet_id INTEGER REFERENCES utilisateurs(id),
    budget_prevu NUMERIC(15,2) DEFAULT 0,
    date_debut DATE,
    date_fin_prevue DATE
);

CREATE TABLE IF NOT EXISTS phases_projet (
    id SERIAL PRIMARY KEY,
    projet_id INTEGER REFERENCES projets(id) ON DELETE CASCADE,
    nom VARCHAR(100) NOT NULL,
    statut VARCHAR(50) DEFAULT 'en_cours',
    date_debut DATE,
    date_fin DATE
);

CREATE TABLE IF NOT EXISTS taches (
    id SERIAL PRIMARY KEY,
    projet_id INTEGER REFERENCES projets(id) ON DELETE CASCADE,
    nom VARCHAR(200) NOT NULL,
    description TEXT,
    statut VARCHAR(50) DEFAULT 'en_cours',
    priorite VARCHAR(20) DEFAULT 'moyenne',
    assigne_a INTEGER REFERENCES utilisateurs(id),
    date_echeance DATE
);

CREATE TABLE IF NOT EXISTS membres_projet (
    id SERIAL PRIMARY KEY,
    projet_id INTEGER REFERENCES projets(id) ON DELETE CASCADE,
    utilisateur_id INTEGER REFERENCES utilisateurs(id),
    role VARCHAR(100) DEFAULT 'membre'
);

CREATE TABLE IF NOT EXISTS jalons (
    id SERIAL PRIMARY KEY,
    projet_id INTEGER REFERENCES projets(id) ON DELETE CASCADE,
    nom VARCHAR(200) NOT NULL,
    date_prevue DATE,
    atteint BOOLEAN DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS risques (
    id SERIAL PRIMARY KEY,
    projet_id INTEGER REFERENCES projets(id) ON DELETE CASCADE,
    description TEXT NOT NULL,
    probabilite VARCHAR(20) DEFAULT 'moyen',
    impact VARCHAR(20) DEFAULT 'moyen',
    statut VARCHAR(50) DEFAULT 'ouvert'
);

CREATE TABLE IF NOT EXISTS budget_depenses (
    id SERIAL PRIMARY KEY,
    projet_id INTEGER REFERENCES projets(id) ON DELETE CASCADE,
    categorie VARCHAR(100),
    montant_prevu NUMERIC(15,2) DEFAULT 0,
    montant_reel NUMERIC(15,2) DEFAULT 0,
    date_depense DATE DEFAULT CURRENT_DATE
);

-- ====================== DONNÉES DE DÉMONSTRATION ======================

INSERT INTO utilisateurs (nom, email, role) VALUES
('Alice Martin', 'alice@company.ma', 'chef_projet'),
('Bob Dupont', 'bob@company.ma', 'chef_projet'),
('Carla Benali', 'carla@company.ma', 'membre'),
('David Tahiri', 'david@company.ma', 'membre'),
('Eva Chaoui', 'eva@company.ma', 'membre'),
('Faisal Ould', 'faisal@company.ma', 'membre');

INSERT INTO projets (nom, description, phase_actuelle, statut, chef_projet_id, budget_prevu, date_debut, date_fin_prevue) VALUES
('Refonte SI RH', 'Modernisation du système d''information RH', 'execution', 'en_cours', 1, 850000, '2025-01-15', '2025-12-31'),
('Plateforme E-Commerce', 'Création boutique en ligne B2B', 'planification', 'en_cours', 2, 1200000, '2025-03-01', '2026-03-01'),
('Migration Cloud', 'Migration infrastructure vers AWS', 'execution', 'en_cours', 1, 600000, '2025-02-01', '2025-09-30'),
('CRM Client', 'Déploiement CRM Salesforce', 'cloture', 'termine', 2, 350000, '2024-06-01', '2025-01-31'),
('Formation Digital', 'Programme de formation interne', 'initiation', 'en_cours', 1, 120000, '2025-05-01', '2025-11-30');

INSERT INTO phases_projet (projet_id, nom, statut, date_debut, date_fin) VALUES
(1, 'Initiation', 'termine', '2025-01-15', '2025-02-15'),
(1, 'Planification', 'termine', '2025-02-16', '2025-03-31'),
(1, 'Exécution', 'en_cours', '2025-04-01', NULL),
(1, 'Clôture', 'en_attente', NULL, NULL),
(2, 'Initiation', 'termine', '2025-03-01', '2025-03-31'),
(2, 'Planification', 'en_cours', '2025-04-01', NULL),
(3, 'Initiation', 'termine', '2025-02-01', '2025-02-28'),
(3, 'Planification', 'termine', '2025-03-01', '2025-03-31'),
(3, 'Exécution', 'en_cours', '2025-04-01', NULL),
(4, 'Initiation', 'termine', '2024-06-01', '2024-06-30'),
(4, 'Planification', 'termine', '2024-07-01', '2024-08-31'),
(4, 'Exécution', 'termine', '2024-09-01', '2024-12-31'),
(4, 'Clôture', 'termine', '2025-01-01', '2025-01-31'),
(5, 'Initiation', 'en_cours', '2025-05-01', NULL);

INSERT INTO taches (projet_id, nom, statut, priorite, assigne_a, date_echeance) VALUES
(1, 'Analyse des besoins RH', 'termine', 'haute', 3, '2025-02-28'),
(1, 'Conception architecture', 'termine', 'haute', 4, '2025-03-31'),
(1, 'Développement module paie', 'en_cours', 'haute', 3, '2025-07-31'),
(1, 'Développement module congés', 'en_cours', 'moyenne', 4, '2025-08-31'),
(1, 'Tests d''intégration', 'en_attente', 'haute', 5, '2025-10-31'),
(2, 'Spécification fonctionnelle', 'termine', 'haute', 5, '2025-04-15'),
(2, 'Design UX/UI', 'en_cours', 'moyenne', 6, '2025-06-30'),
(2, 'Développement backend', 'en_attente', 'haute', 3, '2025-10-31'),
(3, 'Audit infrastructure actuelle', 'termine', 'haute', 4, '2025-03-15'),
(3, 'Plan de migration', 'termine', 'haute', 6, '2025-04-30'),
(3, 'Migration base de données', 'en_cours', 'haute', 4, '2025-07-31'),
(3, 'Migration applicatifs', 'en_attente', 'haute', 3, '2025-09-15'),
(4, 'Paramétrage CRM', 'termine', 'haute', 5, '2024-10-31'),
(4, 'Formation utilisateurs', 'termine', 'moyenne', 6, '2024-12-15'),
(4, 'Go-live', 'termine', 'haute', 5, '2025-01-15'),
(5, 'Identification besoins formation', 'en_cours', 'moyenne', 6, '2025-06-30');

INSERT INTO membres_projet (projet_id, utilisateur_id, role) VALUES
(1, 1, 'chef_projet'), (1, 3, 'developpeur'), (1, 4, 'analyste'), (1, 5, 'testeur'),
(2, 2, 'chef_projet'), (2, 5, 'analyste'), (2, 6, 'designer'),
(3, 1, 'chef_projet'), (3, 4, 'ingenieur'), (3, 6, 'ingenieur'),
(4, 2, 'chef_projet'), (4, 5, 'consultant'), (4, 6, 'formateur'),
(5, 1, 'chef_projet'), (5, 6, 'coordinateur');

INSERT INTO jalons (projet_id, nom, date_prevue, atteint) VALUES
(1, 'Lancement du projet', '2025-01-15', TRUE),
(1, 'Fin conception', '2025-03-31', TRUE),
(1, 'Livraison module paie', '2025-07-31', FALSE),
(1, 'Recette utilisateurs', '2025-11-30', FALSE),
(2, 'Validation cahier des charges', '2025-04-30', TRUE),
(2, 'Prototype validé', '2025-07-31', FALSE),
(3, 'Audit terminé', '2025-03-15', TRUE),
(3, 'Migration BDD terminée', '2025-07-31', FALSE),
(4, 'Go-live CRM', '2025-01-15', TRUE),
(4, 'Clôture projet', '2025-01-31', TRUE),
(5, 'Plan de formation validé', '2025-06-30', FALSE);

INSERT INTO risques (projet_id, description, probabilite, impact, statut) VALUES
(1, 'Résistance au changement des utilisateurs RH', 'eleve', 'eleve', 'ouvert'),
(1, 'Dépassement de budget développement', 'moyen', 'eleve', 'ouvert'),
(1, 'Retard livraison module congés', 'moyen', 'moyen', 'ouvert'),
(2, 'Retard validation fonctionnelle client', 'eleve', 'eleve', 'ouvert'),
(2, 'Dépendance prestataire UX externe', 'faible', 'moyen', 'ouvert'),
(3, 'Incompatibilité applications legacy', 'moyen', 'eleve', 'ouvert'),
(3, 'Perte de données lors migration', 'faible', 'critique', 'ouvert'),
(4, 'Adoption faible CRM par équipes', 'moyen', 'eleve', 'resolu'),
(5, 'Budget insuffisant pour formateurs', 'moyen', 'moyen', 'ouvert');

INSERT INTO budget_depenses (projet_id, categorie, montant_prevu, montant_reel) VALUES
(1, 'Développement', 500000, 520000),
(1, 'Infrastructure', 150000, 130000),
(1, 'Formation', 100000, 45000),
(1, 'Consulting', 100000, 110000),
(2, 'Développement', 700000, 120000),
(2, 'Design', 200000, 80000),
(2, 'Infrastructure', 300000, 30000),
(3, 'Infrastructure AWS', 400000, 310000),
(3, 'Consulting migration', 150000, 160000),
(3, 'Formation équipe', 50000, 20000),
(4, 'Licence Salesforce', 180000, 180000),
(4, 'Consulting', 120000, 125000),
(4, 'Formation', 50000, 48000),
(5, 'Formateurs externes', 80000, 10000),
(5, 'Supports pédagogiques', 40000, 5000);
