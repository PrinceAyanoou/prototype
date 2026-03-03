# 🎓 Guide de Configuration - Backend School Management

## ✅ Configuration XAMPP (par défaut)

### Infos de connexion XAMPP
```
Serveur: localhost
Port: 3306
Utilisateur: root
Mot de passe: (vide)
Base de données: school_management (sera créée)
```

## 🚀 Étapes de démarrage

### Étape 1 : Lancer XAMPP
1. Ouvrir XAMPP Control Panel
2. Cliquer sur **Start** pour **Apache** (optionnel pour cette API)
3. Cliquer sur **Start** pour **MySQL**

Attendez que le statut passe au vert ✅

### Étape 2 : Créer la base de données

#### Option A : Via phpMyAdmin (Interface graphique)
1. Ouvrir http://localhost/phpmyadmin
2. Cliquer sur **Nouvelle base de données**
3. Entrer le nom: `school_management`
4. Choisir le classement: `utf8mb4_unicode_ci`
5. Cliquer sur **Créer**

#### Option B : Via terminal (Ligne de commande)
```bash
# Aller dans le dossier XAMPP MariaDB
cd "C:\xampp\mysql\bin"

# Connecter à MySQL
mysql -u root

# Exe cuter la commande SQL
CREATE DATABASE school_management CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

# Quitter
exit
```

#### Option C : Via le script fourni
```bash
cd backend

# Windows (Command Prompt)
"C:\xampp\mysql\bin\mysql" -u root < setup-db.sql

# Windows (PowerShell)
Get-Content setup-db.sql | & "C:\xampp\mysql\bin\mysql" -u root
```

### Étape 3 : Initialiser Prisma

```bash
cd backend

# Générer le client Prisma
npx prisma generate

# Créer les migrations et appliquer le schéma
npx prisma migrate dev --name init

# (Répondre "y" si demandé)
```

### Étape 4 : Vérifier la connexion

```bash
# Ouvrir Prisma Studio (interface visuelle de la BDD)
npx prisma studio
```

Cela ouvrira http://localhost:5555 - vous pouvez voir la structure complète de la base de données

### Étape 5 : Lancer le serveur

```bash
# Démarrage en mode développement (avec hot-reload)
npm run start:dev

# Ou démarrage simple
npm start
```

Le serveur sera disponible sur : **http://localhost:3000/api**

## 📊 Structure complète créée

Après les migrations, vous aurez les tables suivantes :

### Tables principales
- **schools** - Écoles/Académies
- **users** - Tous les utilisateurs (Créateurs, Admins, Profs, Parents)
- **classes** - Classes (sections)
- **classrooms** - Salles de classe
- **students** - Élèves
- **subjects** - Matières
- **grades** - Notes
- **absences** - Absences
- **schedules** - Emplois du temps
- **payments** - Paiements
- **announcements** - Communiqués
- **admin_actions** - Historique des actions admin
- **teacher_subjects** - Attribution des matières aux profs
- **classroom_subjects** - Matières par salle

### Relations clés
```
School (1) ──────────────────╮
                              ├─→ User (Créateur, Admin, Prof, Parent)
                              ├─→ Class
                              ├─→ Classroom
                              └─→ Subject

User (Professeur) ────→ Grade ←───── Student
                  └────────→ Schedule

User (Parent) ────→ Student ←───── Class
                             └─────→ Classroom

Student ────→ Absence
        └────→ Payment
```

## 🔧 Fichiers de configuration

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

### schema.prisma
✅ Déjà configuré avec tous les modèles nécessaires

## ✅ Vérification

Après chaque étape, vous devriez voir :

```bash
# Étape 3 - Migration successful
✔ Generated Prisma Client
✔ Created migration
✔ Prisma migrate to production-like state completed

# Étape 5 - Serveur lancé
[Nest] 12345 - 03/02/2026, 10:30:45 AM   LOG [NestFactory] Starting Nest application...
[Nest] 12345 - 03/02/2026, 10:30:45 AM   LOG [InstanceLoader] PrismaModule dependencies initialized
[Nest] 12345 - 03/02/2026, 10:30:45 AM   LOG Server running on http://localhost:3000
```

## 🆘 Dépannage

### Erreur : "Can't connect to MySQL server"
- ✅ Vérifier que MySQL est bien lancé dans XAMPP
- ✅ Vérifier que le port 3306 n'est pas bloqué
- ✅ Vérifier la DATABASE_URL dans .env

### Erreur : "Database does not exist"
- ✅ La base de données `school_management` n'a pas été créée
- ✅ Suivre l'Étape 2 ci-dessus

### Erreur : "Connection refused"
- ✅ XAMPP MySQL n'est pas lancé
- ✅ Redémarrer XAMPP MySQL

### Erreur lors de `npx prisma migrate dev`
- ✅ Vérifier que la base de données est bien créée
- ✅ Vérifier que .env a la bonne DATABASE_URL
- ✅ Supprimer le dossier `prisma/migrations` et réessayer

## 📚 Commandes Prisma utiles

```bash
# Voir l'état des migrations
npx prisma migrate status

# Réinitialiser la base (ATTENTION : supprime les données)
npx prisma migrate reset

# Ouvrir Prisma Studio
npx prisma studio

# Voir les plans de migration
npx prisma migrate plan

# Générer seulement le client (sans migrer)
npx prisma generate
```

## 🎯 Résumé rapide

```bash
# 1. Lancer XAMPP MySQL ✅
# 2. Créer la base de données (phpMyAdmin ou script)
cd backend
# 3. Initialiser Prisma
npx prisma migrate dev --name init
# 4. Lancer le serveur
npm run start:dev
# 5. Tester sur http://localhost:3000/api
```

## 📞 Support

Pour plus d'infos sur Prisma :
- https://www.prisma.io/docs/
- https://www.prisma.io/docs/getting-started/quickstart

Pour plus d'infos sur NestJS :
- https://docs.nestjs.com/

---

**Configuration validée pour XAMPP par défaut** ✅
