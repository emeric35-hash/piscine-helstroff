-- =========================================================================
-- Schéma MySQL 8.0 - Complexe Aquatique d'Helstroff (BTS SIO SLAM)
-- =========================================================================

CREATE DATABASE IF NOT EXISTS piscine_helstroff
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE piscine_helstroff;

-- 1. UTILISATEURS (Visiteurs inscrits, Résidents, Administrateurs)
CREATE TABLE utilisateurs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    email VARCHAR(190) NOT NULL UNIQUE,
    mot_de_passe VARCHAR(255) NOT NULL, -- Haché via password_hash() en PHP
    role ENUM('usager', 'admin') NOT NULL DEFAULT 'usager',
    statut_resident ENUM('non_demande', 'en_attente', 'valide', 'refuse') NOT NULL DEFAULT 'non_demande',
    justificatif_resident VARCHAR(255) NULL,
    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_maj_statut DATETIME NULL ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. ACTIVITÉS (Extensible : ajout possible d'aquabike, stages, etc.)
CREATE TABLE activites (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    espace ENUM('bassin_olympique', 'espace_ludique', 'salle_aquagym', 'autre') NOT NULL,
    description TEXT NULL,
    duree_minutes INT NOT NULL DEFAULT 60,
    capacite_max INT NOT NULL DEFAULT 30,
    actif TINYINT(1) NOT NULL DEFAULT 1,
    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 3. CRÉNEAUX (Ouverture/fermeture et jauge pour gestion des flux)
CREATE TABLE creneaux (
    id INT AUTO_INCREMENT PRIMARY KEY,
    activite_id INT NOT NULL,
    date_debut DATETIME NOT NULL,
    date_fin DATETIME NOT NULL,
    jauge_max INT NOT NULL,
    places_reservees INT NOT NULL DEFAULT 0,
    statut ENUM('ouvert', 'ferme', 'annule') NOT NULL DEFAULT 'ouvert',
    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_creneaux_activite FOREIGN KEY (activite_id) REFERENCES activites(id) ON DELETE RESTRICT,
    CONSTRAINT chk_dates CHECK (date_fin > date_debut),
    CONSTRAINT chk_jauge CHECK (places_reservees >= 0 AND places_reservees <= jauge_max)
) ENGINE=InnoDB;

-- 4. TARIFS & FORMULES (Tarif normal, résident, scolaire, famille, préachats)
CREATE TABLE tarifs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    libelle VARCHAR(120) NOT NULL,
    type_offre ENUM('entree_simple', 'carnet_10', 'pass_famille', 'scolaire', 'location_privee') NOT NULL,
    public_cible ENUM('standard', 'resident', 'scolaire', 'famille') NOT NULL DEFAULT 'standard',
    nb_seances INT NOT NULL DEFAULT 1,
    prix_euros DECIMAL(8, 2) NOT NULL,
    actif TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- 5. PRÉACHATS (Portefeuille de séances achetées à l'avance)
CREATE TABLE preachats (
    id INT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id INT NOT NULL,
    tarif_id INT NOT NULL,
    seances_initiales INT NOT NULL,
    seances_restantes INT NOT NULL,
    montant_paye DECIMAL(8, 2) NOT NULL,
    date_achat DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_preachats_user FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE CASCADE,
    CONSTRAINT fk_preachats_tarif FOREIGN KEY (tarif_id) REFERENCES tarifs(id) ON DELETE RESTRICT,
    CONSTRAINT chk_seances CHECK (seances_restantes >= 0 AND seances_restantes <= seances_initiales)
) ENGINE=InnoDB;

-- 6. RÉSERVATIONS (Liées à un créneau et éventuellement à un préachat)
CREATE TABLE reservations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id INT NOT NULL,
    creneau_id INT NOT NULL,
    preachat_id INT NULL,
    nb_places INT NOT NULL DEFAULT 1,
    statut ENUM('confirmee', 'annulee') NOT NULL DEFAULT 'confirmee',
    date_reservation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME NULL ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_res_user FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE CASCADE,
    CONSTRAINT fk_res_creneau FOREIGN KEY (creneau_id) REFERENCES creneaux(id) ON DELETE RESTRICT,
    CONSTRAINT fk_res_preachat FOREIGN KEY (preachat_id) REFERENCES preachats(id) ON DELETE SET NULL,
    CONSTRAINT chk_nb_places CHECK (nb_places > 0)
) ENGINE=InnoDB;

-- 7. JOURNAL D'AUDIT / TRAÇABILITÉ HORODATÉE
CREATE TABLE journal_traces (
    id INT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id INT NULL,
    action_type VARCHAR(60) NOT NULL, -- ex: 'RESERVATION_CREEE', 'ANNULATION', 'STATUT_RESIDENT_VALIDE'
    table_cible VARCHAR(50) NOT NULL,
    id_cible INT NULL,
    details TEXT NULL,
    horodatage DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_trace_user FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- =========================================================================
-- DONNÉES DE DÉMARRAGE (Jeu de test minimal)
-- =========================================================================

INSERT INTO activites (nom, espace, description, duree_minutes, capacite_max) VALUES
('Nage libre 50m', 'bassin_olympique', 'Bassin de compétition 50 m destiné à la nage sportive.', 60, 40),
('Espace ludique enfants', 'espace_ludique', 'Zone de jeux aquatiques encadrée ou libre.', 90, 30),
('Aquagym', 'salle_aquagym', 'Cours collectif encadré.', 45, 20);

INSERT INTO tarifs (libelle, type_offre, public_cible, nb_seances, prix_euros) VALUES
('Entrée simple - Standard', 'entree_simple', 'standard', 1, 5.50),
('Entrée simple - Résident·e', 'entree_simple', 'resident', 1, 3.50),
('Carnet 10 séances - Standard', 'carnet_10', 'standard', 10, 48.00),
('Carnet 10 séances - Résident·e', 'carnet_10', 'resident', 10, 30.00),
('Pass Famille (4 entrées)', 'pass_famille', 'famille', 4, 15.00),
('Séance scolaire', 'scolaire', 'scolaire', 1, 2.00);

INSERT INTO creneaux (activite_id, date_debut, date_fin, jauge_max) VALUES
(1, '2026-12-21 09:00:00', '2026-12-21 10:00:00', 40),
(1, '2026-12-21 12:00:00', '2026-12-21 13:00:00', 40),
(3, '2026-12-21 18:00:00', '2026-12-21 18:45:00', 20);
