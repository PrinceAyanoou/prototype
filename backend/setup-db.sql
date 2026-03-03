-- Création de la base de données pour le système de gestion scolaire
-- Compatible avec XAMPP MySQL par défaut (root, pas de mot de passe)

-- Créer la base de données
CREATE DATABASE IF NOT EXISTS school_management 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

-- Utiliser la base de données
USE school_management;

-- Vérification
SELECT 'Database school_management créée avec succès!' AS Status;
