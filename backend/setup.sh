#!/bin/bash
# Script de configuration automatique du backend
# Compatible avec XAMPP MySQL par défaut

echo ""
echo "===================================="
echo "  CONFIGURATION BACKEND SCHOOL MGMT"
echo "===================================="
echo ""

# Déterminer le chemin de mysql
MYSQL_FOUND=0

if [ -f "/Applications/XAMPP/xamppfiles/bin/mysql" ]; then
    MYSQL_PATH="/Applications/XAMPP/xamppfiles/bin/mysql"
    MYSQL_FOUND=1
elif [ -f "/opt/lampp/bin/mysql" ]; then
    MYSQL_PATH="/opt/lampp/bin/mysql"
    MYSQL_FOUND=1
elif command -v mysql &> /dev/null; then
    MYSQL_PATH="mysql"
    MYSQL_FOUND=1
fi

# Étape 1 : Créer la base de données
echo "[1/4] Création de la base de données 'school_management'..."
echo ""

if [ $MYSQL_FOUND -eq 1 ]; then
    echo "Database URL: mysql://root:@localhost:3306/school_management"
    echo ""
    
    $MYSQL_PATH -u root < setup-db.sql
    
    if [ $? -eq 0 ]; then
        echo "✓ Base de données créée avec succès"
    else
        echo "✗ Erreur lors de la création de la base de données"
        echo "  Assurez-vous que XAMPP MySQL est lancé"
        exit 1
    fi
else
    echo "✗ Impossible de trouver XAMPP MySQL"
    echo ""
    echo "SOLUTION : Créer la base de données manuellement:"
    echo "  1. Ouvrir phpMyAdmin: http://localhost/phpmyadmin"
    echo "  2. Cliquer sur 'Nouvelle base de données'"
    echo "  3. Entrer: school_management"
    echo "  4. Classement: utf8mb4_unicode_ci"
    echo "  5. Créer"
    echo ""
    exit 1
fi

echo ""
echo "[2/4] Génération du client Prisma..."
echo ""

npx prisma generate
if [ $? -ne 0 ]; then
    echo "✗ Erreur lors de la génération du client Prisma"
    exit 1
fi
echo "✓ Client Prisma généré"

echo ""
echo "[3/4] Application des migrations Prisma..."
echo ""

npx prisma migrate dev --name init
if [ $? -ne 0 ]; then
    echo "✗ Erreur lors des migrations"
    echo ""
    echo "SOLUTIONS :"
    echo "  - Vérifier que la base de données 'school_management' existe"
    echo "  - Vérifier que XAMPP MySQL est en cours d'exécution"
    echo "  - Vérifier DATABASE_URL dans .env"
    exit 1
fi
echo "✓ Migrations appliquées avec succès"

echo ""
echo "[4/4] Configuration completed!"
echo ""
echo "===================================="
echo "  ✓ SETUP COMPLETÉ AVEC SUCCÈS"
echo "===================================="
echo ""
echo "Prochaines étapes:"
echo "  1. Ouvrir Prisma Studio (optionnel):"
echo "     npx prisma studio"
echo ""
echo "  2. Lancer le serveur:"
echo "     npm run start:dev"
echo ""
echo "  3. Tester l'API:"
echo "     http://localhost:3000/api"
echo ""
echo "Info connexion:"
echo "  - Database: school_management"
echo "  - User: root (pas de mot de passe)"
echo "  - Host: localhost:3306"
echo ""
