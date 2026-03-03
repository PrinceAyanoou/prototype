# ⚡ DÉMARRAGE RAPIDE - 5 MINUTES

## 🎯 Objectif
Démarrer le backend NestJS + Prisma + XAMPP MySQL

## ✅ Prérequis
- ✅ XAMPP installé (https://www.apachefriends.org/)
- ✅ Node.js v18+ (https://nodejs.org/)
- ✅ npm (inclus avec Node.js)

## 🚀 DÉMARRAGE (Choix votre OS)

### 🪟 WINDOWS PowerShell (Recommandé)
```powershell
cd backend
.\setup.ps1
npm run start:dev
```
✅ **C'est tout !** L'API démarre sur http://localhost:3000

---

### 🪟 WINDOWS CMD
```cmd
cd backend
setup.bat
npm run start:dev
```

---

### 🐧 LINUX / 🍎 macOS
```bash
cd backend
bash setup.sh
npm run start:dev
```

---

## 📊 Qu'est-ce qui se passe

Le script setup.ps1 automatiquement:
1. ✅ Lance XAMPP MySQL
2. ✅ Crée base de données `school_management`
3. ✅ Génère le client Prisma
4. ✅ Applique les migrations
5. ✅ Tout est prêt!

Puis vous lancez:
```bash
npm run start:dev
```

Et l'API est accessible sur **http://localhost:3000/api**

---

## 📱 Frontend Flutter

Dans un nouvel terminal:
```bash
cd mobile_app
flutter run
```

---

## ✅ Vérification Rapide

### API répond
```
http://localhost:3000/api
```

### Prisma Studio (interface graphique)
```bash
npx prisma studio
# Ouvre http://localhost:5555
```

---

## 🆘 Problème?

### ❌ "Can't connect to MySQL"
```bash
# XAMPP MySQL n'est pas lancé
# Ouvrir C:\xampp\xampp-control.exe
# Cliquer Start (MySQL)
```

### ❌ "Database does not exist"
```bash
# Relancer le script setup
.\setup.ps1
```

### ❌ "Port 3000 already in use"
```bash
# Changer port dans .env
PORT=3001
```

---

## 📚 Pour en savoir plus

- **CONFIG-PRISMA.md** - Configuration détaillée
- **SETUP-GUIDE.md** - Guide complet
- **PRISMA-README.md** - Tout sur Prisma
- **PRISMA-CHECKLIST.md** - Checklist vérification

---

## 📞 Besoin d'aide?

1. Lire **CONFIG-PRISMA.md** (5 min)
2. Exécuter diagnostic:
   ```bash
   node diagnose-prisma.js
   ```
3. Vérifier XAMPP est bien configuré

---

## 🎯 Résumé
```bash
# 1. Terminal 1
cd backend && .\setup.ps1 && npm run start:dev

# 2. Terminal 2 (optionnel - Interface graphique)
npx prisma studio

# 3. Terminal 3 (Flutter app)
cd mobile_app && flutter run
```

**[EN 5 MINUTES: Backend + Frontend démarrés!]** ✅
