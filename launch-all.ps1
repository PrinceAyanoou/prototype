#!/usr/bin/env pwsh

# Script de lancement complet de l'application
# Backend + Frontend Flutter

Write-Host ""
Write-Host "================================" -ForegroundColor Cyan
Write-Host "  LANCEMENT COMPLET -- BACKEND + FLUTTER" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# Vérification du répertoire
$backendPath = "C:\Prototype\backend"
$frontendPath = "C:\Prototype\mobile_app"

Write-Host "[1/3] Lancement du Backend NestJS..." -ForegroundColor Yellow
Write-Host "Path: $backendPath" -ForegroundColor Gray

# Lancer le backend dans une fenêtre PowerShell séparée
Start-Process -FilePath "powershell" -ArgumentList "-Command", "cd '$backendPath'; npm run start:dev" -WindowStyle Normal

Write-Host "✓ Backend lancé (vérifiez la fenêtre PowerShell)" -ForegroundColor Green
Write-Host ""

Write-Host "En attente de 5 secondes pour que le backend démarre..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

Write-Host ""
Write-Host "[2/3] Vérification des appareils Flutter..." -ForegroundColor Yellow

Set-Location $frontendPath
$devices = flutter devices --output=json | ConvertFrom-Json

if ($devices.devices.Count -eq 0) {
    Write-Host "✗ Aucun appareil ou émulateur trouvé!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Solutions:" -ForegroundColor Yellow
    Write-Host "  • Lancer l'Android Emulator" -ForegroundColor Cyan
    Write-Host "  • Ou connecter un appareil physique"Cyan
    Write-Host ""
    exit 1
}

Write-Host "✓ Appareils trouvés:" -ForegroundColor Green
foreach ($device in $devices.devices) {
    Write-Host "  - $($device.name) ($($device.platform))" -ForegroundColor Gray
}

Write-Host ""
Write-Host "[3/3] Lancement de l'application Flutter..." -ForegroundColor Yellow
Write-Host ""

# Lancer Flutter run
flutter run

Write-Host ""
Write-Host "================================" -ForegroundColor Green
Write-Host "  ✓ APPLICATION LANCÉE" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
