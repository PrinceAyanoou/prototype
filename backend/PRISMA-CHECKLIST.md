# Checklist de démarrage - Backend School Management

## ✅ Pré-requis Système

- [ ] **XAMPP installé** (avec MySQL/MariaDB)
  - Télécharger: https://www.apachefriends.org/
  - Version recommandée: XAMPP 8.0 ou plus

- [ ] **Node.js installé** (v18+)
  - Vérifier: `node --version`
  - Télécharger: https://nodejs.org/

- [ ] **npm installé** (v9+)
  - Vérifier: `npm --version`
  - Inclus avec Node.js

- [ ] **Git installé** (optionnel mais recommandé)
  - Vérifier: `git --version`

## ✅ Configuration XAMPP (Par défaut)

```
Host: localhost
Port: 3306
Utilisateur: root
Mot de passe: (vide)
Base de données: school_management (sera créée)
```

**⚠️ IMPORTANT :** Ne pas changer les paramètres par défaut de XAMPP

## ✅ Structure du Projet

```
backend/
├── .env                          ✓ Configuré avec credentials XAMPP
├── .env.example                  ✓ Template fourni
├── prisma/
│   └── schema.prisma            ✓ Schéma complet avec 15 modèles
├── src/
│   ├── auth/                    ✓ Module authentification
│   ├── school/                  ✓ Module école
│   ├── user/                    ✓ Module utilisateurs
│   ├── class/                   ✓ Module classes
│   ├── classroom/               ✓ Module salles
│   ├── student/                 ✓ Module élèves
│   ├── grade/                   ✓ Module notes
│   ├── absence/                 ✓ Module absences
│   ├── announcement/            ✓ Module communiqués
│   ├── payment/                 ✓ Module paiements
│   ├── schedule/                ✓ Module emploi du temps
│   ├── statistics/              ✓ Module statistiques
│   └── prisma/
│       └── prisma.service.ts    ✓ Service Prisma configuré
├── package.json                 ✓ Dépendances complètes
├── nest-cli.json               ✓ Configuration NestJS
├── tsconfig.json               ✓ Configuration TypeScript
├── setup-db.sql                ✓ Script création BDD
├── setup.bat                   ✓ Script setup Windows
├── setup.sh                    ✓ Script setup Linux/macOS
├── SETUP-GUIDE.md              ✓ Guide complet
└── README.md                   ✓ Documentation

```

## ✅ Étapes de Configuration

### 1️⃣ Lancer XAMPP MySQL

**Windows :**
1. Ouvrir `C:\xampp\xampp-control.exe`
2. Cliquer sur **Start** à côté de **MySQL**
3. Attendre que cela passe au vert ✅

**Linux/macOS :**
```bash
sudo /opt/lampp/manager-linux.run &
# ou
sudo /opt/lampp/lampp start
```

### 2️⃣ Créer la base de données

**Option A : Script automatique (Recommandé)**
```bash
cd backend

# Windows
setup.bat

# Linux/macOS
bash setup.sh
```

**Option B : phpMyAdmin**
1. Ouvrir http://localhost/phpmyadmin
2. Nw base de données → `school_management`
3. Puis exécuter setup.bat ou setup.sh

**Option C : Terminal mysql**
```bash
"C:\xampp\mysql\bin\mysql" -u root < setup-db.sql
```

### 3️⃣ Installer les dépendances Node.js

```bash
cd backend
npm install
```

### 4️⃣ Générer le client Prisma

```bash
npx prisma generate
```

### 5️⃣ Appliquer les migrations

```bash
npx prisma migrate dev --name init
```

Répondre **"y"** si demandé de confirmer.

### 6️⃣ Vérifier Prisma Studio (optionnel)

```bash
npx prisma studio
```

Cela ouvrira http://localhost:5555

### 7️⃣ Lancer le serveur

```bash
npm run start:dev
```

Vous devriez voir :
```
[Nest] 12345  - 03/02/2026, 10:30:45 AM   LOG [NestFactory] Starting Nest application...
...
[Nest] 12345  - 03/02/2026, 10:30:45 AM   LOG Server running on http://localhost:3000
```

## ✅ Tests de Vérification

### Test 1 : Connexion à la base de données
```bash
npx prisma db execute --stdin < /dev/null
```

Ou simplement vérifier qu'aucune erreur n'apparaît au démarrage du serveur.

### Test 2 : API disponible
```
GET http://localhost:3000/api/school/statistics/all
```

Devrait retourner une réponse (même si erreur d'authentification, c'est bon signe)

### Test 3 : Prisma Studio
```bash
npx prisma studio
```

Ouvrir http://localhost:5555 et vérifier les tables

## 📋 Configuration des fichiers

### .env
```env
DATABASE_URL="mysql://root:@localhost:3306/school_management"
JWT_SECRET="your-secret-key-change-this-in-production"
JWT_EXPIRES_IN="7d"
PORT=3000
NODE_ENV=development
UPLOAD_DESTINATION=./uploads
MAX_FILE_SIZE=5242880
```

**POINTS CLÉS :**
- ✅ Pas de mot de passe pour root (XAMPP par défaut)
- ✅ Database: `school_management` (créée par script)
- ✅ Port 3306 (MySQL standard)
- ✅ Charset: utf8mb4 (recommandé)

### prisma/schema.prisma
```prisma
datasource db {
  provider = "mysql"
  url      = env("DATABASE_URL")
}
```

**AUTOMATIQUE :** 
- ✅ Lit la DATABASE_URL depuis .env
- ✅ Compatible avec XAMPP MySQL
- ✅ Supporte MariaDB

## 🆘 Dépannage

| Problème | Solution |
|----------|----------|
| **Error: P1000 - Can't reach database server** | XAMPP MySQL n'est pas lancé → État du contrôle XAMPP |
| **Error: P1003 - Database does not exist** | Base `school_management` manquante → Exécuter setup.bat |
| **Error: access denied for user 'root'** | Vérifier DATABASE_URL dans .env (pas de mot de passe) |
| **npm ERR! Not in a Node.js project** | Être dans le dossier `backend` |
| **prisma command not found** | Installer: `npm install -D prisma` |
| **Port 3000 already in use** | Changer PORT dans .env ou : `netstat -ano \| find /i "listening"` |

## 📊 Modèles Prisma

Le schéma inclut ces modèles :

1. **School** - Écoles
2. **User** - Tous les utilisateurs (4 rôles)
3. **Subject** - Matières
4. **TeacherSubject** - Attribution matières/profs
5. **Class** - Classes (sections)
6. **PaymentDeadline** - Échéances de paiement
7. **EvaluationMethod** - Méthodes d'évaluation
8. **Classroom** - Salles de classe
9. **ClassroomSubject** - Matières par salle
10. **Student** - Élèves
11. **Grade** - Notes
12. **Absence** - Absences
13. **Schedule** - Emplois du temps
14. **Payment** - Paiements
15. **Announcement** - Communiqués
16. **AdminAction** - Actions admin

## ✅ Validation Finale

Avant de considérer le setup terminé :

- [ ] XAMPP MySQL est lancé et vert ✅
- [ ] Base de données `school_management` existe
- [ ] `npm install` a réussi sans erreurs
- [ ] `npx prisma generate` a réussi
- [ ] `npx prisma migrate dev --name init` a réussi
- [ ] `npm run start:dev` affiche "Server running on port 3000"
- [ ] Aucune erreur de connexion à la base de données

## 🚀 Commandes Rapides

```bash
# Setup complet (Windows)
cd backend && setup.bat

# Setup complet (Linux/macOS)
cd backend && bash setup.sh

# Lancer le serveur
npm run start:dev

# Ouvrir Prisma Studio
npx prisma studio

# Voir l'état des migrations
npx prisma migrate status

# Reset la base (ATTENTION : supprime les données)
npx prisma migrate reset

# Vérifier les dépendances
npm list
```

## 📞 Ressources

- **Prisma Docs:** https://www.prisma.io/docs/
- **NestJS Docs:** https://docs.nestjs.com/
- **XAMPP Support:** https://www.apachefriends.org/
- **MySQL/MariaDB:** https://mariadb.org/

---

**Configuration de Prisma pour XAMPP par défaut** ✅  
Dernière mise à jour: 03/02/2026
