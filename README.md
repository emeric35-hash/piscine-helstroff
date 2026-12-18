# Complexe Aquatique d'Helstroff (BTS SIO SLAM)

Application de gestion et de réservation pour le complexe aquatique d'Helstroff (site usager en PHP pur + back-office en Java + base de données MySQL), le tout conteneurisé avec Docker.

## Stack technique
- **Web (usagers)** : PHP 8.2 (architecture MVC), Apache
- **Base de données** : MySQL 8.0 (gérée via phpMyAdmin)
- **Administration** : Java (Swing/JavaFX + JDBC) — *à venir dans `admin_java/`*
- **Environnement** : Docker & Docker Compose

## Structure du projet
```text
piscine_helstroff/
├── admin_java/         # Application lourde d'administration (Java)
├── config/             # Configuration (database.php pour la connexion PDO)
├── controllers/        # Contrôleurs MVC
├── models/             # Modèles MVC (requêtes SQL)
├── public/             # Point d'entrée web (index.php)
├── sql/                # Script de création et données de test (schema.sql)
├── static/             # CSS, JS, images
├── views/              # Vues HTML/PHP
├── .env                # Variables secrètes (ignoré par Git)
├── .env.example        # Modèle de configuration (versionné sur Git)
├── Dockerfile          # Image PHP 8.2 + Apache + pdo_mysql
└── docker-compose.yml  # Orchestration des conteneurs (web, db, phpmyadmin)