<?php
// 1. Les informations de connexion (les mêmes que dans ton fichier .env)
$hote   = 'db';                 // Nom du conteneur MySQL dans Docker
$bdd    = 'piscine_helstroff';  // Nom de ta base de données
$user   = 'piscine_user';       // Nom d'utilisateur
$mdp    = 'motdepasse_secret';  // Mot de passe

// 2. Tentative de connexion à MySQL avec PDO
try {
    // On crée la connexion ($pdo)
    $pdo = new PDO(
        "mysql:host=$hote;dbname=$bdd;charset=utf8",
        $user,
        $mdp
    );

    // On demande à PDO d'afficher les erreurs SQL si on fait une faute
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

} catch (PDOException $erreur) {
    // Si la connexion échoue, on arrête tout et on affiche pourquoi
    die("Erreur de connexion : " . $erreur->getMessage());
}
