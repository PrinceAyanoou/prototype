# 🚀 LANCEMENT DE L'APPLICATION

## ✅ État actuel

### Backend
✅ Migrations Prisma appliquées  
✅ Client Prisma généré  
✅ Code compilé (TypeScript → JavaScript)  

### Frontend
✅ Dépendances Flutter installées  
✅ Éeimens prêts à compiler  
✅ Configuration API prête (10.0.2.2:3000 pour émulateur Android)  

---

## 🎯 Pour lancer l'application

### Option 1 : Script PowerShell (Recommandé pour Windows)

Ouvrez PowerShell et exécutez:

```powershell
C:\Prototype\start-app.ps1
```

Ou:

```powershell
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
C:\Prototype\start-app.ps1
```

### Option 2 : Script Batch (Classique)

Ouvrez CMD et exécutez:

```cmd
C:\Prototype\launch-all.bat
```

### Option 3 : Manuellement (2 terminaux)

**Terminal 1 - Backend:**
```powershell
cd C:\Prototype\backend
npm run start:dev
```

**Terminal 2 - Frontend:**
```powershell
cd C:\Prototype\mobile_app
flutter run
```

---

## 📱 Appareils supportés

### Émulateur Android
```
Configuration prête pour 10.0.2.2:3000
(adresse spéciale pour accéder à localhost depuis l'émulateur)
```

### Appareil physique
Mettre à jour le BaseUrl dans `lib/utils/constants.dart`:
```dart
static const String baseUrl = 'http://192.168.1.X:3000/api';
// Remplacer X par votre IP locale
```

---

## 🔄 Flux de démarrage

```
1. Terminal 1 est lancé (Backend NestJS)
   ├─ npm run start:dev
   └─ ✓ Serveur sur http://localhost:3000

2. Timer 10 secondes (attente démarrage backend)

3. Terminal 2 est lancé (Flutter)
   ├─ flutter run
   ├─ Détecte appareils
   └─ ✓ App se lance sur l'appareil/émulateur
```

---

## ✅ Vérifications

### Backend répond
```
GET http://localhost:3000/api/health
```
Devrait retourner une réponse (même erreur 404 est ok, c'est que le serveur répond)

### App se connecte
À l'ouverture de l'app, elle devrait tentater de se connecter à l'API

---

## 🎮 Contrôles Flutter

Une fois l'app lancée:

| Touche | Action |
|--------|--------|
| `r` | Hot reload (recharge rapide) |
| `R` | Hot restart (redémarrage) |
| `q` | Quitter l'app |
| `d` | Détacher (garder l'app ouverte) |

---

## 🆘 Problèmes courants

### "Cannot find emulator"
```
→ Lancer l'émulateur Android manuellement
→ Ou connecter un appareil physique
```

### "Cannot connect to backend"
```
→ Vérifier que npm run start:dev tournée
→ Vérifier le BaseUrl dans constants.dart
→ Pour émulateur: http://10.0.2.2:3000/api
```

### "Port 3000 already in use"
```
→ Changer PORT dans backend/.env
→ Mettre à jour le BaseUrl en conséquence
```

---

## 📊 Architecture

```
Utilisateur
    ↓
[Émulateur / Appareil]
    │
    ├→ Flutter App
    │   └→ API Service (10.0.2.2:3000)
    │
    └→ HTTP Request
        │
        ↓
    [PC Local - Backend]
        │
        ├→ NestJS Server (localhost:3000)
        │   └→ Prisma ORM
        │
        └→ [XAMPP MySQL]
            └→ school_management DB
```

---

## 🎉 Résumé

Vous pouvez maintenant:

✅ Lancer l'app complète avec: `C:\Prototype\start-app.ps1`  
✅ Le backend démarre automatiquement  
✅ Le frontend se compile et se lance  
✅ L'app se connecte à l'API  

**Durée totale:** ~2-3 minutes du démarrage à l'app fonctionnelle 🚀
