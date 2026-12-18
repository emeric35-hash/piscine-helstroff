<?php
// 1. On récupère la variable $pdo qui est dans database.php
require_once __DIR__ . '/../config/database.php';

// 2. On demande à MySQL toutes les lignes de la table "activites"
$requete = $pdo->query("SELECT nom, duree_minutes, capacite_max FROM activites");

// 3. On range le résultat dans un tableau PHP
$activites = $requete->fetchAll();
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Piscine d'Helstroff</title>
</head>
<body>
    <h1>Connexion réussie !</h1>
    <p>Voici les activités enregistrées dans la base de données :</p>

    <ul>
        <!-- 4. On fait une boucle pour afficher chaque activité une par une -->
        <?php foreach ($activites as $une_activite): ?>
            <li>
                <strong><?= $une_activite['nom'] ?></strong>
                — Durée : <?= $une_activite['duree_minutes'] ?> min
                — Places max : <?= $une_activite['capacite_max'] ?>
            </li>
        <?php endforeach; ?>
    </ul>
</body>
</html>
