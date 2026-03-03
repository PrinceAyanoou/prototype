@echo off
REM Script de configuration automatique du backend
REM Compatible avec XAMPP MySQL par défaut

setlocal enabledelayedexpansion

echo.
echo ====================================
echo   CONFIGURATION BACKEND SCHOOL MGMT
echo ====================================
echo.

REM Vérifier les chemins XAMPP communs
set XAMPP_MYSQL_PATH1=C:\xampp\mysql\bin\mysql.exe
set XAMPP_MYSQL_PATH2=C:\Program Files\xampp\mysql\bin\mysql.exe
set XAMPP_MYSQL_PATH3=C:\Program Files (x86)\xampp\mysql\bin\mysql.exe

set MYSQL_FOUND=0

if exist "%XAMPP_MYSQL_PATH1%" (
    set MYSQL_PATH=%XAMPP_MYSQL_PATH1%
    set MYSQL_FOUND=1
) else if exist "%XAMPP_MYSQL_PATH2%" (
    set MYSQL_PATH=%XAMPP_MYSQL_PATH2%
    set MYSQL_FOUND=1
) else if exist "%XAMPP_MYSQL_PATH3%" (
    set MYSQL_PATH=%XAMPP_MYSQL_PATH3%
    set MYSQL_FOUND=1
)

REM Étape 1 : Créer la base de données
echo [1/4] Création de la base de données 'school_management'...
echo.

if !MYSQL_FOUND! equ 1 (
    echo Database URL: mysql://root:@localhost:3306/school_management
    echo.
    "!MYSQL_PATH!" -u root < setup-db.sql
    
    if !errorlevel! equ 0 (
        echo ✓ Base de données créée avec succès
    ) else (
        echo ✗ Erreur lors de la création de la base de données
        echo   Assurez-vous que XAMPP MySQL est lancé
        echo   Lancez manuellement: "C:\xampp\mysql\bin\mysql.exe" -u root
        pause
        exit /b 1
    )
) else (
    echo ✗ Impossible de trouver XAMPP MySQL
    echo.
    echo Les chemins vérifiés :
    echo   - %XAMPP_MYSQL_PATH1%
    echo   - %XAMPP_MYSQL_PATH2%
    echo   - %XAMPP_MYSQL_PATH3%
    echo.
    echo SOLUTION : Créer la base de données manuellement via phpMyAdmin:
    echo   1. Ouvrir http://localhost/phpmyadmin
    echo   2. Cliquer sur "Nouvelle base de données"
    echo   3. Entrer: school_management
    echo   4. Classement: utf8mb4_unicode_ci
    echo   5. Créer
    echo.
    pause
)

echo.
echo [2/4] Génération du client Prisma...
echo.

call npm list @prisma/client >nul 2>&1
if !errorlevel! neq 0 (
    echo ✗ @prisma/client non installé
    echo   Installer les dépendances: npm install
    pause
    exit /b 1
)

call npx prisma generate
if !errorlevel! neq 0 (
    echo ✗ Erreur lors de la génération du client Prisma
    pause
    exit /b 1
)
echo ✓ Client Prisma généré

echo.
echo [3/4] Application des migrations Prisma...
echo.

call npx prisma migrate dev --name init
if !errorlevel! neq 0 (
    echo ✗ Erreur lors des migrations
    echo.
    echo SOLUTIONS :
    echo   - Vérifier que la base de données 'school_management' existe
    echo   - Vérifier que XAMPP MySQL est en cours d'exécution
    echo   - Vérifier DATABASE_URL dans .env
    pause
    exit /b 1
)
echo ✓ Migrations appliquées avec succès

echo.
echo [4/4] Configuration completed!
echo.
echo ====================================
echo   ✓ SETUP COMPLETÉ AVEC SUCCÈS
echo ====================================
echo.
echo Prochaines étapes:
echo   1. Ouvrir Prisma Studio (optionnel):
echo      npx prisma studio
echo.
echo   2. Lancer le serveur:
echo      npm run start:dev
echo.
echo   3. Tester l'API:
echo      http://localhost:3000/api
echo.
echo Info connexion:
echo   - Database: school_management
echo   - User: root (pas de mot de passe)
echo   - Host: localhost:3306
echo.
pause

endlocal
