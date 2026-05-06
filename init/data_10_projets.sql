-- ============================================================
--  DONNÉES DE TEST — 10 PROJETS (Méthode PMI)
--  À exécuter APRÈS gestion_projet_pmi.sql
--  (les 3 premiers utilisateurs + projet 1 sont déjà insérés)
-- ============================================================

-- ============================================================
-- NETTOYAGE (si vous repartez de zéro sur les données d'exemple)
-- ============================================================
-- TRUNCATE utilisateurs, projets, membres_projet, phases_projet,
--          taches, jalons, risques, budget_depenses, documents
-- RESTART IDENTITY CASCADE;

-- ============================================================
-- 1. UTILISATEURS (15 membres d'équipe)
-- ============================================================
INSERT INTO utilisateurs (nom, email, mot_de_passe_hash, poste) VALUES
-- IDs 1-3 déjà insérés dans le script initial
('Fatima Zohra',    'fatima@example.com',    'hash_4',  'Chef de projet'),
('Karim Tazi',      'karim@example.com',     'hash_5',  'Développeur Senior'),
('Nadia Berrada',   'nadia@example.com',     'hash_6',  'UX Designer'),
('Omar Senhaji',    'omar@example.com',      'hash_7',  'DevOps Engineer'),
('Leila Chaoui',    'leila@example.com',     'hash_8',  'Chef de projet'),
('Mehdi Alaoui',    'mehdi@example.com',     'hash_9',  'Développeur Backend'),
('Zineb Fassi',     'zineb@example.com',     'hash_10', 'Analyste Fonctionnel'),
('Hassan Benkirane','hassan@example.com',    'hash_11', 'Architecte Logiciel'),
('Samira Idrissi',  'samira@example.com',    'hash_12', 'Chef de projet'),
('Rachid Lahlou',   'rachid@example.com',    'hash_13', 'Développeur Frontend'),
('Houda Chraibi',   'houda@example.com',     'hash_14', 'Testeur QA'),
('Amine Filali',    'amine@example.com',     'hash_15', 'Scrum Master');


-- ============================================================
-- 2. PROJETS (10 projets, projet 1 déjà inséré)
-- ============================================================
INSERT INTO projets (code_projet, nom, description, date_debut, date_fin_prevue, date_fin_reelle, budget_prevu, phase_actuelle, chef_projet_id) VALUES
('PROJ-002', 'Portail E-Commerce B2B',
 'Plateforme de vente en ligne pour clients professionnels avec catalogue, devis et facturation',
 '2024-03-01', '2024-12-31', '2025-01-15', 750000.00, 'cloture', 4),

('PROJ-003', 'Application Mobile CRM',
 'CRM mobile cross-platform iOS/Android pour la force de vente terrain',
 '2024-06-01', '2025-03-31', NULL, 320000.00, 'execution', 8),

('PROJ-004', 'Infrastructure Cloud Migration',
 'Migration de l''infrastructure on-premise vers AWS avec haute disponibilité',
 '2024-09-01', '2025-06-30', NULL, 980000.00, 'execution', 1),

('PROJ-005', 'Système de Business Intelligence',
 'Mise en place d''un entrepôt de données et tableaux de bord décisionnels Power BI',
 '2025-01-15', '2025-09-30', NULL, 430000.00, 'planification', 12),

('PROJ-006', 'Refonte Site Institutionnel',
 'Redesign complet du site web corporate avec CMS headless et SEO optimisé',
 '2025-02-01', '2025-07-31', NULL, 180000.00, 'execution', 4),

('PROJ-007', 'Plateforme RH Self-Service',
 'Portail employés pour congés, fiches de paie, formation et évaluation annuelle',
 '2025-03-01', '2025-11-30', NULL, 560000.00, 'planification', 8),

('PROJ-008', 'Système IoT Industrie 4.0',
 'Collecte et analyse temps réel des données machines via capteurs IoT',
 '2024-11-01', '2025-08-31', NULL, 1200000.00, 'execution', 1),

('PROJ-009', 'Application de Gestion Documentaire',
 'GED avec OCR, workflow de validation et archivage légal conforme RGPD',
 '2025-04-01', '2025-12-31', NULL, 290000.00, 'initiation', 12),

('PROJ-010', 'Chatbot Service Client IA',
 'Assistant conversationnel IA intégré au site et au CRM pour le support client 24/7',
 '2025-05-01', '2025-10-31', NULL, 215000.00, 'initiation', 4);


-- ============================================================
-- 3. MEMBRES_PROJET
-- ============================================================
-- PROJ-002 : Portail E-Commerce (clôturé)
INSERT INTO membres_projet (projet_id, utilisateur_id, role_projet, date_affectation) VALUES
(2, 4,  'Chef de projet',          '2024-03-01'),
(2, 5,  'Développeur principal',   '2024-03-01'),
(2, 6,  'UX Designer',             '2024-03-01'),
(2, 9,  'Développeur Backend',     '2024-04-01'),
(2, 14, 'Testeur QA',              '2024-09-01');

-- PROJ-003 : CRM Mobile
INSERT INTO membres_projet (projet_id, utilisateur_id, role_projet, date_affectation) VALUES
(3, 8,  'Chef de projet',          '2024-06-01'),
(3, 5,  'Développeur Mobile',      '2024-06-01'),
(3, 6,  'UX/UI Designer',          '2024-06-01'),
(3, 10, 'Analyste Fonctionnel',    '2024-06-01'),
(3, 14, 'Testeur QA',              '2024-10-01');

-- PROJ-004 : Cloud Migration
INSERT INTO membres_projet (projet_id, utilisateur_id, role_projet, date_affectation) VALUES
(4, 1,  'Chef de projet',          '2024-09-01'),
(4, 7,  'DevOps Lead',             '2024-09-01'),
(4, 11, 'Architecte Cloud',        '2024-09-01'),
(4, 9,  'Développeur Backend',     '2024-10-01');

-- PROJ-005 : BI
INSERT INTO membres_projet (projet_id, utilisateur_id, role_projet, date_affectation) VALUES
(5, 12, 'Chef de projet',          '2025-01-15'),
(5, 3,  'Analyste Données',        '2025-01-15'),
(5, 10, 'Analyste Fonctionnel',    '2025-01-15'),
(5, 11, 'Architecte Data',         '2025-02-01');

-- PROJ-006 : Refonte Site
INSERT INTO membres_projet (projet_id, utilisateur_id, role_projet, date_affectation) VALUES
(6, 4,  'Chef de projet',          '2025-02-01'),
(6, 6,  'UX Designer Lead',        '2025-02-01'),
(6, 13, 'Développeur Frontend',    '2025-02-01'),
(6, 14, 'Testeur QA',              '2025-04-01');

-- PROJ-007 : RH Self-Service
INSERT INTO membres_projet (projet_id, utilisateur_id, role_projet, date_affectation) VALUES
(7, 8,  'Chef de projet',          '2025-03-01'),
(7, 2,  'Développeuse',            '2025-03-01'),
(7, 9,  'Développeur Backend',     '2025-03-01'),
(7, 3,  'Analyste Fonctionnel',    '2025-03-01'),
(7, 15, 'Scrum Master',            '2025-03-01');

-- PROJ-008 : IoT
INSERT INTO membres_projet (projet_id, utilisateur_id, role_projet, date_affectation) VALUES
(8, 1,  'Chef de projet',          '2024-11-01'),
(8, 7,  'DevOps/IoT Engineer',     '2024-11-01'),
(8, 11, 'Architecte Système',      '2024-11-01'),
(8, 5,  'Développeur Embarqué',    '2024-11-01'),
(8, 14, 'Testeur',                 '2025-04-01');

-- PROJ-009 : GED
INSERT INTO membres_projet (projet_id, utilisateur_id, role_projet, date_affectation) VALUES
(9, 12, 'Chef de projet',          '2025-04-01'),
(9, 2,  'Développeuse',            '2025-04-01'),
(9, 10, 'Analyste Fonctionnel',    '2025-04-01');

-- PROJ-010 : Chatbot IA
INSERT INTO membres_projet (projet_id, utilisateur_id, role_projet, date_affectation) VALUES
(10, 4,  'Chef de projet',         '2025-05-01'),
(10, 5,  'Développeur IA',         '2025-05-01'),
(10, 13, 'Développeur Frontend',   '2025-05-01');


-- ============================================================
-- 4. PHASES_PROJET (5 phases × 10 projets)
-- ============================================================

-- PROJ-002 (Clôturé)
INSERT INTO phases_projet (projet_id, nom_phase, ordre, date_debut, date_fin_prevue, statut) VALUES
(2,'initiation',    1,'2024-03-01','2024-03-31','termine'),
(2,'planification', 2,'2024-04-01','2024-05-31','termine'),
(2,'execution',     3,'2024-06-01','2024-11-30','termine'),
(2,'controle',      4,'2024-06-01','2024-12-15','termine'),
(2,'cloture',       5,'2024-12-16','2025-01-15','termine');

-- PROJ-003 (Exécution)
INSERT INTO phases_projet (projet_id, nom_phase, ordre, date_debut, date_fin_prevue, statut) VALUES
(3,'initiation',    1,'2024-06-01','2024-06-30','termine'),
(3,'planification', 2,'2024-07-01','2024-08-31','termine'),
(3,'execution',     3,'2024-09-01','2025-02-28','en_cours'),
(3,'controle',      4,'2024-09-01','2025-03-15','en_cours'),
(3,'cloture',       5,'2025-03-16','2025-03-31','en_attente');

-- PROJ-004 (Exécution)
INSERT INTO phases_projet (projet_id, nom_phase, ordre, date_debut, date_fin_prevue, statut) VALUES
(4,'initiation',    1,'2024-09-01','2024-09-30','termine'),
(4,'planification', 2,'2024-10-01','2024-11-30','termine'),
(4,'execution',     3,'2024-12-01','2025-05-31','en_cours'),
(4,'controle',      4,'2024-12-01','2025-06-15','en_cours'),
(4,'cloture',       5,'2025-06-16','2025-06-30','en_attente');

-- PROJ-005 (Planification)
INSERT INTO phases_projet (projet_id, nom_phase, ordre, date_debut, date_fin_prevue, statut) VALUES
(5,'initiation',    1,'2025-01-15','2025-01-31','termine'),
(5,'planification', 2,'2025-02-01','2025-03-31','en_cours'),
(5,'execution',     3,'2025-04-01','2025-08-31','en_attente'),
(5,'controle',      4,'2025-04-01','2025-09-15','en_attente'),
(5,'cloture',       5,'2025-09-16','2025-09-30','en_attente');

-- PROJ-006 (Exécution)
INSERT INTO phases_projet (projet_id, nom_phase, ordre, date_debut, date_fin_prevue, statut) VALUES
(6,'initiation',    1,'2025-02-01','2025-02-14','termine'),
(6,'planification', 2,'2025-02-15','2025-03-15','termine'),
(6,'execution',     3,'2025-03-16','2025-06-30','en_cours'),
(6,'controle',      4,'2025-03-16','2025-07-15','en_cours'),
(6,'cloture',       5,'2025-07-16','2025-07-31','en_attente');

-- PROJ-007 (Planification)
INSERT INTO phases_projet (projet_id, nom_phase, ordre, date_debut, date_fin_prevue, statut) VALUES
(7,'initiation',    1,'2025-03-01','2025-03-31','termine'),
(7,'planification', 2,'2025-04-01','2025-05-31','en_cours'),
(7,'execution',     3,'2025-06-01','2025-10-31','en_attente'),
(7,'controle',      4,'2025-06-01','2025-11-15','en_attente'),
(7,'cloture',       5,'2025-11-16','2025-11-30','en_attente');

-- PROJ-008 (Exécution)
INSERT INTO phases_projet (projet_id, nom_phase, ordre, date_debut, date_fin_prevue, statut) VALUES
(8,'initiation',    1,'2024-11-01','2024-11-30','termine'),
(8,'planification', 2,'2024-12-01','2025-01-31','termine'),
(8,'execution',     3,'2025-02-01','2025-07-31','en_cours'),
(8,'controle',      4,'2025-02-01','2025-08-15','en_cours'),
(8,'cloture',       5,'2025-08-16','2025-08-31','en_attente');

-- PROJ-009 (Initiation)
INSERT INTO phases_projet (projet_id, nom_phase, ordre, date_debut, date_fin_prevue, statut) VALUES
(9,'initiation',    1,'2025-04-01','2025-04-30','en_cours'),
(9,'planification', 2,'2025-05-01','2025-06-30','en_attente'),
(9,'execution',     3,'2025-07-01','2025-11-30','en_attente'),
(9,'controle',      4,'2025-07-01','2025-12-15','en_attente'),
(9,'cloture',       5,'2025-12-16','2025-12-31','en_attente');

-- PROJ-010 (Initiation)
INSERT INTO phases_projet (projet_id, nom_phase, ordre, date_debut, date_fin_prevue, statut) VALUES
(10,'initiation',    1,'2025-05-01','2025-05-31','en_cours'),
(10,'planification', 2,'2025-06-01','2025-06-30','en_attente'),
(10,'execution',     3,'2025-07-01','2025-09-30','en_attente'),
(10,'controle',      4,'2025-07-01','2025-10-15','en_attente'),
(10,'cloture',       5,'2025-10-16','2025-10-31','en_attente');


-- ============================================================
-- 5. TACHES (4 à 6 tâches par projet, phases liées dynamiquement)
-- ============================================================
-- Note : les IDs de phases_projet démarrent à 6 (1-5 = PROJ-001)
-- PROJ-002 phases : 6=init,7=plan,8=exec,9=ctrl,10=cloture
-- PROJ-003        : 11,12,13,14,15
-- PROJ-004        : 16,17,18,19,20
-- PROJ-005        : 21,22,23,24,25
-- PROJ-006        : 26,27,28,29,30
-- PROJ-007        : 31,32,33,34,35
-- PROJ-008        : 36,37,38,39,40
-- PROJ-009        : 41,42,43,44,45
-- PROJ-010        : 46,47,48,49,50

-- ── PROJ-002 (Clôturé) ──────────────────────────────────────
INSERT INTO taches (projet_id, phase_id, titre, description, priorite, statut, date_debut_prevue, date_fin_prevue, date_fin_reelle, assigne_a) VALUES
(2,7,'Rédaction cahier des charges','Spécifications fonctionnelles et techniques','haute','termine','2024-04-01','2024-04-30','2024-04-28',4),
(2,8,'Développement module catalogue','Catalogue produits avec filtres et recherche','haute','termine','2024-06-01','2024-08-31','2024-08-25',5),
(2,8,'Intégration passerelle paiement','Stripe + virement bancaire B2B','critique','termine','2024-07-01','2024-09-30','2024-10-05',9),
(2,8,'Interface devis et facturation','Génération PDF automatique','normale','termine','2024-08-01','2024-10-31','2024-10-28',5),
(2,9,'Tests de charge et performance','Simulation 500 utilisateurs simultanés','haute','termine','2024-11-01','2024-11-30','2024-11-25',14),
(2,10,'Formation équipe client','Sessions de formation et documentation','normale','termine','2024-12-16','2025-01-10','2025-01-10',4);

-- ── PROJ-003 (Exécution) ────────────────────────────────────
INSERT INTO taches (projet_id, phase_id, titre, description, priorite, statut, date_debut_prevue, date_fin_prevue, date_fin_reelle, assigne_a) VALUES
(3,11,'Maquettes UX/UI','Wireframes et prototypes Figma','haute','termine','2024-06-01','2024-06-30','2024-06-28',6),
(3,12,'Architecture technique','Choix framework React Native + API REST','haute','termine','2024-07-01','2024-07-31','2024-07-30',8),
(3,13,'Module gestion contacts','CRUD contacts, import CSV, doublons','critique','termine','2024-09-01','2024-10-31','2024-10-29',5),
(3,13,'Module opportunités commerciales','Pipeline de vente, stages, prévisions','haute','en_cours','2024-11-01','2025-01-31',NULL,5),
(3,13,'Synchronisation hors-ligne','Mode offline avec sync différée','haute','en_cours','2025-01-01','2025-02-28',NULL,9),
(3,14,'Tests unitaires et intégration','Couverture min 80%','normale','a_faire','2025-02-01','2025-03-15',NULL,14);

-- ── PROJ-004 (Cloud Migration) ──────────────────────────────
INSERT INTO taches (projet_id, phase_id, titre, description, priorite, statut, date_debut_prevue, date_fin_prevue, date_fin_reelle, assigne_a) VALUES
(4,16,'Audit infrastructure existante','Inventaire serveurs, BDD, applications','critique','termine','2024-09-01','2024-09-30','2024-09-27',7),
(4,17,'Architecture AWS cible','VPC, ECS, RDS, CloudFront, S3','critique','termine','2024-10-01','2024-11-15','2024-11-10',11),
(4,18,'Migration base de données','PostgreSQL vers RDS Multi-AZ','critique','en_cours','2024-12-01','2025-02-28',NULL,7),
(4,18,'Migration applicatifs','Conteneurisation Docker + ECS','haute','en_cours','2025-01-01','2025-04-30',NULL,5),
(4,18,'Mise en place CI/CD','GitHub Actions + CodePipeline AWS','haute','en_cours','2025-02-01','2025-03-31',NULL,7),
(4,19,'Tests de bascule','Dry-run migration complète en staging','critique','a_faire','2025-04-01','2025-05-31',NULL,11);

-- ── PROJ-005 (BI) ────────────────────────────────────────────
INSERT INTO taches (projet_id, phase_id, titre, description, priorite, statut, date_debut_prevue, date_fin_prevue, date_fin_reelle, assigne_a) VALUES
(5,21,'Cartographie des sources de données','Identification et qualification des sources','haute','termine','2025-01-15','2025-01-31','2025-01-29',3),
(5,22,'Modélisation entrepôt de données','Schéma en étoile, dimensions, faits','haute','en_cours','2025-02-01','2025-03-15',NULL,11),
(5,22,'Spécifications rapports Power BI','Maquettes des 12 tableaux de bord','normale','en_cours','2025-02-15','2025-03-31',NULL,10),
(5,23,'Développement pipelines ETL','Airflow, transformations dbt','haute','a_faire','2025-04-01','2025-06-30',NULL,3),
(5,23,'Développement dashboards','Publication Power BI Service','normale','a_faire','2025-05-01','2025-08-31',NULL,13),
(5,24,'Validation métier','Recette avec directions Finance et Vente','haute','a_faire','2025-07-01','2025-09-15',NULL,12);

-- ── PROJ-006 (Refonte Site) ──────────────────────────────────
INSERT INTO taches (projet_id, phase_id, titre, description, priorite, statut, date_debut_prevue, date_fin_prevue, date_fin_reelle, assigne_a) VALUES
(6,27,'Design system','Couleurs, typographie, composants Storybook','haute','termine','2025-02-15','2025-03-10','2025-03-08',6),
(6,28,'Développement templates','Pages : accueil, services, blog, contact','haute','en_cours','2025-03-16','2025-05-31',NULL,13),
(6,28,'Intégration CMS Strapi','Modèles de contenu et API GraphQL','normale','en_cours','2025-04-01','2025-05-31',NULL,13),
(6,28,'Optimisation SEO et performance','Core Web Vitals, sitemap, schema.org','normale','a_faire','2025-05-01','2025-06-30',NULL,6),
(6,29,'Tests compatibilité navigateurs','Chrome, Firefox, Safari, Edge, mobile','normale','a_faire','2025-06-01','2025-06-30',NULL,14),
(6,30,'Mise en production et redirections','DNS, SSL, redirections 301','haute','a_faire','2025-07-16','2025-07-31',NULL,4);

-- ── PROJ-007 (RH Self-Service) ───────────────────────────────
INSERT INTO taches (projet_id, phase_id, titre, description, priorite, statut, date_debut_prevue, date_fin_prevue, date_fin_reelle, assigne_a) VALUES
(7,31,'Ateliers de recueil besoins','Interviews DRH, managers, employés','haute','termine','2025-03-01','2025-03-31','2025-03-28',10),
(7,32,'Rédaction user stories','Backlog complet prioritisé','haute','en_cours','2025-04-01','2025-04-30',NULL,15),
(7,32,'Architecture microservices','Services : congés, paie, formation, eval','haute','en_cours','2025-04-15','2025-05-31',NULL,8),
(7,33,'Module gestion des congés','Demande, validation N+1, soldes','critique','a_faire','2025-06-01','2025-07-31',NULL,2),
(7,33,'Module bulletins de paie','Consultation et téléchargement PDF','haute','a_faire','2025-06-01','2025-08-31',NULL,9),
(7,33,'Module évaluation annuelle','Formulaires 360°, objectifs SMART','normale','a_faire','2025-08-01','2025-10-31',NULL,2);

-- ── PROJ-008 (IoT) ───────────────────────────────────────────
INSERT INTO taches (projet_id, phase_id, titre, description, priorite, statut, date_debut_prevue, date_fin_prevue, date_fin_reelle, assigne_a) VALUES
(8,36,'Installation capteurs pilotes','Déploiement 50 capteurs ligne A','critique','termine','2024-11-01','2024-11-30','2024-11-28',7),
(8,37,'Architecture data pipeline','MQTT broker, Kafka, InfluxDB','critique','termine','2024-12-01','2025-01-15','2025-01-12',11),
(8,38,'Développement gateway IoT','Agrégation et normalisation données','haute','en_cours','2025-02-01','2025-04-30',NULL,5),
(8,38,'Dashboard temps réel','Grafana + alertes anomalies ML','haute','en_cours','2025-03-01','2025-06-30',NULL,13),
(8,38,'Module maintenance prédictive','Modèle ML détection pannes','critique','en_cours','2025-04-01','2025-07-31',NULL,11),
(8,39,'Tests charge capteurs','Simulation 1000 capteurs simultanés','normale','a_faire','2025-06-01','2025-07-31',NULL,14);

-- ── PROJ-009 (GED) ───────────────────────────────────────────
INSERT INTO taches (projet_id, phase_id, titre, description, priorite, statut, date_debut_prevue, date_fin_prevue, date_fin_reelle, assigne_a) VALUES
(9,41,'Cadrage et étude de faisabilité','Analyse existant, benchmark solutions GED','haute','en_cours','2025-04-01','2025-04-20',NULL,12),
(9,41,'Rédaction charte projet','Périmètre, objectifs, livrables, budget','normale','a_faire','2025-04-21','2025-04-30',NULL,10),
(9,42,'Choix solution technique','Alfresco vs développement sur mesure','haute','a_faire','2025-05-01','2025-05-31',NULL,2),
(9,42,'Plan de migration documentaire','Inventaire + plan de reprise 500k docs','normale','a_faire','2025-06-01','2025-06-30',NULL,10);

-- ── PROJ-010 (Chatbot IA) ────────────────────────────────────
INSERT INTO taches (projet_id, phase_id, titre, description, priorite, statut, date_debut_prevue, date_fin_prevue, date_fin_reelle, assigne_a) VALUES
(10,46,'Analyse intentions et FAQ','Collecte 200 questions types support','haute','en_cours','2025-05-01','2025-05-20',NULL,4),
(10,46,'Choix stack IA','LLM provider, RAG, vector DB','critique','a_faire','2025-05-10','2025-05-31',NULL,5),
(10,47,'Fine-tuning modèle','Entraînement sur données support client','critique','a_faire','2025-06-01','2025-06-30',NULL,5),
(10,47,'Intégration CRM','Escalade vers agent humain, logs conversations','haute','a_faire','2025-06-15','2025-06-30',NULL,13);


-- ============================================================
-- 6. JALONS
-- ============================================================
INSERT INTO jalons (projet_id, phase_id, titre, description, date_prevue, date_reelle, atteint) VALUES
-- PROJ-002 (tous atteints)
(2,6,'Kick-off validé','Réunion de lancement avec le client','2024-03-15','2024-03-15',TRUE),
(2,7,'CDC approuvé','Cahier des charges signé','2024-04-30','2024-04-28',TRUE),
(2,8,'Beta plateforme disponible','Version beta accessible aux testeurs','2024-10-31','2024-11-05',TRUE),
(2,10,'Go-live','Mise en production officielle','2025-01-15','2025-01-15',TRUE),

-- PROJ-003
(3,11,'Kick-off projet','Lancement officiel','2024-06-05','2024-06-05',TRUE),
(3,12,'Maquettes validées','Validation UX par le client','2024-08-31','2024-08-28',TRUE),
(3,13,'Module contacts livré','Recette fonctionnelle','2024-10-31','2024-10-29',TRUE),
(3,15,'Livraison app stores','Publication iOS & Android','2025-03-31',NULL,FALSE),

-- PROJ-004
(4,16,'Audit terminé','Rapport d''audit remis','2024-09-30','2024-09-27',TRUE),
(4,17,'Architecture validée','Validation architecte + DSI','2024-11-15','2024-11-10',TRUE),
(4,18,'Bascule BDD production','Migration base de données terminée','2025-02-28',NULL,FALSE),
(4,20,'Migration complète','100% workloads sur AWS','2025-06-30',NULL,FALSE),

-- PROJ-005
(5,21,'Périmètre validé','Sources de données identifiées','2025-01-31','2025-01-29',TRUE),
(5,22,'Modèle données approuvé','Validation schéma DWH','2025-03-31',NULL,FALSE),
(5,23,'Premiers dashboards livrés','Tableaux de bord Finance','2025-07-31',NULL,FALSE),

-- PROJ-006
(6,27,'Design system livré','Charte graphique validée','2025-03-10','2025-03-08',TRUE),
(6,28,'Recette intermédiaire','Pages principales développées','2025-05-31',NULL,FALSE),
(6,30,'Mise en ligne','Site en production','2025-07-31',NULL,FALSE),

-- PROJ-007
(7,31,'Ateliers terminés','Besoins validés par la DRH','2025-03-31','2025-03-28',TRUE),
(7,32,'Backlog finalisé','User stories complètes et estimées','2025-05-31',NULL,FALSE),
(7,33,'Module congés en prod','Premier module déployé','2025-07-31',NULL,FALSE),

-- PROJ-008
(8,36,'Pilote capteurs OK','50 capteurs opérationnels','2024-11-30','2024-11-28',TRUE),
(8,37,'Architecture validée','Data pipeline fonctionnel','2025-01-15','2025-01-12',TRUE),
(8,38,'Dashboard v1 livré','Monitoring temps réel opérationnel','2025-06-30',NULL,FALSE),
(8,40,'Déploiement complet','1000 capteurs en production','2025-08-31',NULL,FALSE),

-- PROJ-009
(9,41,'Charte projet signée','Lancement officiel projet GED','2025-04-30',NULL,FALSE),
(9,42,'Solution choisie','Décision technologique validée','2025-05-31',NULL,FALSE),

-- PROJ-010
(10,46,'Kick-off IA','Lancement avec équipe data science','2025-05-15',NULL,FALSE),
(10,47,'Prototype chatbot','Démo fonctionnelle interne','2025-06-30',NULL,FALSE);


-- ============================================================
-- 7. RISQUES
-- ============================================================
INSERT INTO risques (projet_id, description, probabilite, impact, plan_mitigation, statut, responsable_id) VALUES
-- PROJ-002 (clôturé, risques résolus)
(2,'Retard intégration paiement bancaire','eleve','critique','Anticiper les délais Banque Populaire, prévoir 4 semaines buffer','resolu',4),
(2,'Non-conformité RGPD données clients','faible','critique','Audit RGPD préalable + DPO impliqué dès la conception','resolu',4),

-- PROJ-003
(3,'Fragmentation OS Android (versions multiples)','eleve','eleve','Tests sur 15 devices réels + BrowserStack','en_cours',8),
(3,'Refus des commerciaux d''adopter l''outil','moyen','eleve','Implication chef des ventes, formation terrain, champions utilisateurs','identifie',8),
(3,'Performance mode offline insuffisante','moyen','moyen','POC technique offline avant développement complet','en_cours',5),

-- PROJ-004
(4,'Interruption de service lors de la migration','eleve','critique','Migration par vagues, bascule nuit weekend, rollback plan documenté','en_cours',1),
(4,'Dépassement des coûts AWS (cloud sprawl)','moyen','eleve','Tagging ressources obligatoire, alertes budgétaires AWS Budgets','identifie',7),
(4,'Compétences AWS insuffisantes en interne','faible','moyen','Formation AWS Solutions Architect, appui consultant externe','resolu',1),

-- PROJ-005
(5,'Qualité des données sources insuffisante','eleve','eleve','Profilage données en amont, règles de qualité dbt tests','en_cours',12),
(5,'Résistance des directions à partager leurs données','moyen','moyen','Sponsor COMEX impliqué, charte gouvernance données signée','identifie',12),

-- PROJ-006
(6,'Dérive du périmètre (scope creep)','moyen','moyen','Comité de pilotage mensuel, gestion change requests formalisée','en_cours',4),
(6,'Incompatibilité CMS avec l''hébergement existant','faible','eleve','Préqualification technique hébergeur avant choix CMS','resolu',13),

-- PROJ-007
(7,'Résistance du service paie à l''automatisation','eleve','eleve','Implication DRH et DSI, atelier co-construction, formation','identifie',8),
(7,'Conformité légale bulletins de paie dématérialisés','moyen','critique','Validation juriste et expert-comptable avant développement','identifie',8),
(7,'Retard recrutement développeur senior manquant','moyen','moyen','Ouverture poste parallèle + ESN en backup','en_cours',15),

-- PROJ-008
(8,'Interférences réseau industriel avec IoT','eleve','eleve','Audit réseau WiFi industriel, déploiement réseau dédié 5G','en_cours',7),
(8,'Fiabilité des capteurs en environnement difficile','moyen','eleve','Certification IP67, tests température -20°C à +80°C','en_cours',11),
(8,'Faux positifs alertes maintenance prédictive','eleve','moyen','Seuil de confiance ML > 95%, validation expert maintenance','identifie',11),

-- PROJ-009
(9,'Périmètre sous-estimé (volume documentaire réel)','moyen','eleve','Audit documentaire exhaustif en phase initiation','identifie',12),
(9,'Conformité RGPD archivage légal','eleve','critique','Juriste RGPD + archiviste légal dans l''équipe projet','identifie',12),

-- PROJ-010
(10,'Hallucinations du modèle IA (réponses erronées)','eleve','critique','RAG sur base de connaissances validée, human-in-the-loop obligatoire','identifie',4),
(10,'Coûts API LLM supérieurs aux estimations','moyen','moyen','Benchmark providers, cache sémantique, limite tokens par requête','identifie',5),
(10,'Refus clients finaux d''interagir avec un bot','moyen','eleve','Design conversationnel humain, escalade agent transparent','identifie',4);


-- ============================================================
-- 8. BUDGET_DEPENSES
-- ============================================================
INSERT INTO budget_depenses (projet_id, phase_id, categorie, montant_prevu, montant_reel, date_depense, description) VALUES
-- PROJ-002 (clôturé, toutes dépenses réelles connues)
(2,7,'Ressources humaines',    150000.00, 148000.00, '2024-04-30', 'Équipe projet planification et spécifications'),
(2,8,'Ressources humaines',    350000.00, 365000.00, '2024-11-30', 'Développement et intégration'),
(2,8,'Licences et outils',      40000.00,  38500.00, '2024-07-01', 'Stripe, outils CI/CD, serveurs staging'),
(2,9,'Tests et qualité',        25000.00,  22000.00, '2024-11-30', 'Tests de charge, outils QA'),
(2,10,'Formation et déploiement',15000.00,  14200.00, '2025-01-15', 'Formation client, mise en production'),

-- PROJ-003
(3,12,'Ressources humaines',   100000.00,  98000.00, '2024-08-31', 'Planification et conception'),
(3,13,'Ressources humaines',   160000.00, 142000.00, '2025-02-28', 'Développement mobile (en cours)'),
(3,13,'Licences et outils',     20000.00,  18500.00, '2024-09-01', 'BrowserStack, Figma, Expo'),
(3,13,'Infrastructure',         15000.00,   9000.00, '2025-01-01', 'API servers, services cloud'),

-- PROJ-004
(4,17,'Ressources humaines',   120000.00, 118000.00, '2024-11-30', 'Architecture et planification'),
(4,18,'Ressources humaines',   500000.00, 280000.00, '2025-04-30', 'Équipe migration (en cours)'),
(4,18,'Infrastructure AWS',    200000.00, 145000.00, '2025-04-30', 'Coûts AWS estimés sur 12 mois'),
(4,18,'Conseil externe',        80000.00,  60000.00, '2025-03-31', 'Consultant AWS certifié'),

-- PROJ-005
(5,22,'Ressources humaines',    80000.00,  42000.00, '2025-03-31', 'Phase planification et modélisation'),
(5,23,'Ressources humaines',   250000.00,   0.00,    NULL,         'Développement ETL et dashboards (prévu)'),
(5,23,'Licences Power BI',      35000.00,   0.00,    NULL,         'Power BI Premium (prévu)'),
(5,23,'Infrastructure data',    50000.00,   0.00,    NULL,         'Serveur Airflow, dbt Cloud (prévu)'),

-- PROJ-006
(6,27,'Ressources humaines',    30000.00,  28000.00, '2025-03-15', 'Design system'),
(6,28,'Ressources humaines',    95000.00,  45000.00, '2025-04-30', 'Développement (en cours)'),
(6,28,'Licences et outils',     10000.00,   9200.00, '2025-03-16', 'Strapi Cloud, hébergement, domaine'),
(6,30,'Maintenance 1 an',       20000.00,   0.00,    NULL,         'TMA post-production (prévu)'),

-- PROJ-007
(7,32,'Ressources humaines',    80000.00,  38000.00, '2025-05-31', 'Planification et conception'),
(7,33,'Ressources humaines',   380000.00,   0.00,    NULL,         'Développement 3 modules (prévu)'),
(7,33,'Licences',               40000.00,   0.00,    NULL,         'Outils RH, signature électronique (prévu)'),

-- PROJ-008
(8,37,'Matériel IoT',          300000.00, 295000.00, '2025-01-31', 'Capteurs, gateways, câblage'),
(8,38,'Ressources humaines',   500000.00, 220000.00, '2025-04-30', 'Développement plateforme (en cours)'),
(8,38,'Infrastructure cloud',  200000.00,  85000.00, '2025-04-30', 'InfluxDB Cloud, Kafka, Grafana'),
(8,38,'Conseil IA/ML',         100000.00,  40000.00, '2025-04-30', 'Expert modèle maintenance prédictive'),

-- PROJ-009
(9,41,'Ressources humaines',    30000.00,   8000.00, '2025-04-30', 'Cadrage et étude faisabilité'),
(9,42,'Ressources humaines',   130000.00,   0.00,    NULL,         'Planification et choix solution (prévu)'),
(9,43,'Développement/Intégration',100000.00,0.00,    NULL,         'GED + OCR (prévu)'),

-- PROJ-010
(10,46,'Ressources humaines',   45000.00,  12000.00, '2025-05-31', 'Cadrage et analyse intentions'),
(10,47,'Coûts API LLM',         50000.00,   0.00,    NULL,         'Budget tokens OpenAI / Anthropic (prévu)'),
(10,48,'Ressources humaines',   90000.00,   0.00,    NULL,         'Développement chatbot (prévu)'),
(10,48,'Intégration CRM',       20000.00,   0.00,    NULL,         'Connecteur CRM (prévu)');


-- ============================================================
-- 9. DOCUMENTS
-- ============================================================
INSERT INTO documents (projet_id, phase_id, nom_fichier, type_document, url, uploaded_by) VALUES
-- PROJ-002
(2,6,'Charte_PROJ002_ECommerce.pdf','charte_projet','https://drive.example.com/proj002/charte.pdf',4),
(2,7,'Plan_Projet_PROJ002.pdf','plan_projet','https://drive.example.com/proj002/plan.pdf',4),
(2,10,'Rapport_Cloture_PROJ002.pdf','rapport','https://drive.example.com/proj002/rapport_cloture.pdf',4),

-- PROJ-003
(3,11,'Charte_PROJ003_CRM.pdf','charte_projet','https://drive.example.com/proj003/charte.pdf',8),
(3,12,'Plan_Projet_PROJ003.pdf','plan_projet','https://drive.example.com/proj003/plan.pdf',8),
(3,13,'Rapport_Avancement_Mars2025.pdf','rapport','https://drive.example.com/proj003/rapport_mars.pdf',8),

-- PROJ-004
(4,16,'Charte_PROJ004_Cloud.pdf','charte_projet','https://drive.example.com/proj004/charte.pdf',1),
(4,17,'Plan_Migration_AWS.pdf','plan_projet','https://drive.example.com/proj004/plan_aws.pdf',11),
(4,18,'Rapport_Avancement_T1_2025.pdf','rapport','https://drive.example.com/proj004/rapport_t1.pdf',1),

-- PROJ-005
(5,21,'Charte_PROJ005_BI.pdf','charte_projet','https://drive.example.com/proj005/charte.pdf',12),
(5,22,'Plan_Projet_BI.pdf','plan_projet','https://drive.example.com/proj005/plan.pdf',12),

-- PROJ-006
(6,26,'Charte_PROJ006_Site.pdf','charte_projet','https://drive.example.com/proj006/charte.pdf',4),
(6,27,'Design_System_v1.pdf','plan_projet','https://drive.example.com/proj006/design_system.pdf',6),

-- PROJ-007
(7,31,'Charte_PROJ007_RH.pdf','charte_projet','https://drive.example.com/proj007/charte.pdf',8),
(7,32,'Backlog_User_Stories.pdf','plan_projet','https://drive.example.com/proj007/backlog.pdf',15),

-- PROJ-008
(8,36,'Charte_PROJ008_IoT.pdf','charte_projet','https://drive.example.com/proj008/charte.pdf',1),
(8,37,'Architecture_IoT_v2.pdf','plan_projet','https://drive.example.com/proj008/architecture.pdf',11),
(8,38,'Rapport_Avancement_IoT_Fev25.pdf','rapport','https://drive.example.com/proj008/rapport_fev.pdf',1),

-- PROJ-009
(9,41,'Charte_PROJ009_GED.pdf','charte_projet','https://drive.example.com/proj009/charte.pdf',12),

-- PROJ-010
(10,46,'Charte_PROJ010_Chatbot.pdf','charte_projet','https://drive.example.com/proj010/charte.pdf',4);


-- ============================================================
-- VÉRIFICATION RAPIDE
-- ============================================================
SELECT 'utilisateurs' AS table_name, COUNT(*) AS nb FROM utilisateurs
UNION ALL SELECT 'projets',        COUNT(*) FROM projets
UNION ALL SELECT 'membres_projet', COUNT(*) FROM membres_projet
UNION ALL SELECT 'phases_projet',  COUNT(*) FROM phases_projet
UNION ALL SELECT 'taches',         COUNT(*) FROM taches
UNION ALL SELECT 'jalons',         COUNT(*) FROM jalons
UNION ALL SELECT 'risques',        COUNT(*) FROM risques
UNION ALL SELECT 'budget_depenses',COUNT(*) FROM budget_depenses
UNION ALL SELECT 'documents',      COUNT(*) FROM documents;
