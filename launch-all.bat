@echo off
REM Script de lancement de l'application complète

setlocal enabledelayedexpansion

cd /d C:\Prototype

echo.
echo =====================================
echo   LANCEMENT COMPLET - BACKEND + FLUTTER
echo =====================================
echo.

REM Terminal 1 : Backend
echo [1/2] Lancement du Backend...
echo.
start "School Management Backend" cmd /k "cd /d C:\Prototype\backend && npm run build && node dist/main.js"

REM Attendre que le backend démarre
timeout /t 8 /nobreak

REM Terminal 2 : Frontend
echo.
echo [2/2] Lancement du Frontend Flutter...
echo.
start "School Management App" cmd /k "cd /d C:\Prototype\mobile_app && flutter run -d emulator-5554"

echo.
echo =====================================
echo   LANCEMENT COMPLÈTE !
echo =====================================
echo.
echo Fenêtres ouvertes:
echo   • Backend: "School Management Backend"
echo   • Frontend: "School Management App"
echo.
echo L'app devrait s'afficher sur l'émulateur/appareil...
echo.

endlocal
