# Lancement simple et direct

Write-Host "Lancement du backend..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'C:\Prototype\backend'; npm run build; node dist/main.js"

Write-Host "Attente de 10 secondes..."
Start-Sleep -Seconds 10

Write-Host "Lancement du frontend..." -ForegroundColor Cyan
Set-Location 'C:\Prototype\mobile_app'
flutter run -d emulator-5554
