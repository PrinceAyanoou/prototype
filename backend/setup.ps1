#!/usr/bin/env pwsh
# Script PowerShell de configuration Prisma pour XAMPP
# Compatible avec Windows PowerShell et PowerShell Core

param(
    [switch]$SkipDbCreate = $false,
    [switch]$SkipMigrate = $false,
    [switch]$SkipInstall = $false
)

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  CONFIGURATION PRISMA - XAMPP" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Colors
$Success = "Green"
$Error = "Red"
$Info = "Cyan"
$Warning = "Yellow"

# Trouver le chemin de XAMPP MySQL
Write-Host "[1/5] Détection de XAMPP MySQL..." -ForegroundColor $Info

$xamppPaths = @(
    "C:\xampp\mysql\bin\mysql.exe",
    "C:\Program Files\xampp\mysql\bin\mysql.exe",
    "C:\Program Files (x86)\xampp\mysql\bin\mysql.exe"
)

$mysqlPath = $null
foreach ($path in $xamppPaths) {
    if (Test-Path $path) {
        $mysqlPath = $path
        Write-Host "✓ XAMPP MySQL trouvé: $path" -ForegroundColor $Success
        break
    }
}

if (-not $mysqlPath -and -not $SkipDbCreate) {
    Write-Host ""
    Write-Host "⚠ XAMPP MySQL non trouvé" -ForegroundColor $Warning
    Write-Host ""
    Write-Host "Chemins vérifiés:" -ForegroundColor $Warning
    $xamppPaths | ForEach-Object { Write-Host "  • $_" }
    Write-Host ""
    Write-Host "SOLUTION: Créer la base manuellement:" -ForegroundColor $Info
    Write-Host "  1. Ouvrir: http://localhost/phpmyadmin" -ForegroundColor $Info
    Write-Host "  2. Nouvelle base de données" -ForegroundColor $Info
    Write-Host "  3. Nom: school_management" -ForegroundColor $Info
    Write-Host "  4. Collation: utf8mb4_unicode_ci" -ForegroundColor $Info
    Write-Host ""
}

# Créer la base de données
if ($mysqlPath -and -not $SkipDbCreate) {
    Write-Host ""
    Write-Host "[2/5] Création de la base de données..." -ForegroundColor $Info
    Write-Host "Database: mysql://root:@localhost:3306/school_management" -ForegroundColor $Info
    Write-Host ""
    
    try {
        $sqlContent = Get-Content "setup-db.sql" -Raw -ErrorAction Stop
        $sqlContent | & $mysqlPath "-u" "root" 2>&1 | ForEach-Object {
            if ($_ -match "error|Error|ERROR") {
                Write-Host "✗ $_" -ForegroundColor $Error
            } else {
                Write-Host "✓ $_" -ForegroundColor $Success
            }
        }
        Write-Host "✓ Base de données créée" -ForegroundColor $Success
    }
    catch {
        Write-Host "✗ Erreur: $_" -ForegroundColor $Error
        Write-Host "  Assurez-vous que XAMPP MySQL est lancé" -ForegroundColor $Warning
        if ($SkipDbCreate -eq $false) {
            exit 1
        }
    }
}
else {
    Write-Host "[2/5] Création BDD ignorée (-SkipDbCreate)" -ForegroundColor $Warning
}

# Installer les dépendances
if (-not $SkipInstall) {
    Write-Host ""
    Write-Host "[3/5] Vérification des dépendances npm..." -ForegroundColor $Info
    
    $prismaInstalled = npm list @prisma/client 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Dépendances manquantes, installation en cours..." -ForegroundColor $Warning
        npm install
        if ($LASTEXITCODE -ne 0) {
            Write-Host "✗ Erreur lors de l'installation npm" -ForegroundColor $Error
            exit 1
        }
    }
    Write-Host "✓ Dépendances installées" -ForegroundColor $Success
} else {
    Write-Host "[3/5] Installation npm ignorée (-SkipInstall)" -ForegroundColor $Warning
}

# Générer le client Prisma
Write-Host ""
Write-Host "[4/5] Génération du client Prisma..." -ForegroundColor $Info

npx prisma generate 2>&1 | ForEach-Object {
    if ($_ -match "Error|error") {
        Write-Host "! $_" -ForegroundColor $Warning
    }
}

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Client Prisma généré" -ForegroundColor $Success
} else {
    Write-Host "✗ Erreur génération Prisma" -ForegroundColor $Error
    exit 1
}

# Appliquer les migrations
if (-not $SkipMigrate) {
    Write-Host ""
    Write-Host "[5/5] Application des migrations..." -ForegroundColor $Info
    Write-Host ""
    
    npx prisma migrate dev --name init
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "====================================" -ForegroundColor Green
        Write-Host "  ✓ CONFIGURATION COMPLÈTE" -ForegroundColor Green
        Write-Host "====================================" -ForegroundColor Green
        Write-Host ""
        Write-Host "✓ Base de données: school_management" -ForegroundColor $Success
        Write-Host "✓ User: root (XAMPP par défaut)" -ForegroundColor $Success
        Write-Host "✓ Host: localhost:3306" -ForegroundColor $Success
        Write-Host "✓ Prisma Client: Généré" -ForegroundColor $Success
        Write-Host "✓ Migrations: Appliquées" -ForegroundColor $Success
        Write-Host ""
        Write-Host "Prochaines étapes:" -ForegroundColor $Info
        Write-Host "  1. Ouvrir Prisma Studio (optionnel):" -ForegroundColor $Info
        Write-Host "     npx prisma studio" -ForegroundColor $Info
        Write-Host ""
        Write-Host "  2. Démarrer le serveur:" -ForegroundColor $Info
        Write-Host "     npm run start:dev" -ForegroundColor $Info
        Write-Host ""
        Write-Host "  3. L'API sera disponible sur:" -ForegroundColor $Info
        Write-Host "     http://localhost:3000/api" -ForegroundColor $Info
        Write-Host ""
    } else {
        Write-Host ""
        Write-Host "✗ Erreur lors des migrations" -ForegroundColor $Error
        Write-Host ""
        Write-Host "Vérifiez:" -ForegroundColor $Warning
        Write-Host "  • XAMPP MySQL est lancé" -ForegroundColor $Warning
        Write-Host "  • La base 'school_management' existe" -ForegroundColor $Warning
        Write-Host "  • DATABASE_URL dans .env est correcte" -ForegroundColor $Warning
        Write-Host ""
        exit 1
    }
} else {
    Write-Host "[5/5] Migrations ignorées (-SkipMigrate)" -ForegroundColor $Warning
    Write-Host ""
    Write-Host "Pour appliquer les migrations manuellement:" -ForegroundColor $Info
    Write-Host "  npx prisma migrate dev --name init" -ForegroundColor $Info
    Write-Host ""
}

Write-Host "Pour plus d'infos, consulter:" -ForegroundColor $Info
Write-Host "  • SETUP-GUIDE.md" -ForegroundColor $Info
Write-Host "  • PRISMA-CHECKLIST.md" -ForegroundColor $Info
Write-Host ""
