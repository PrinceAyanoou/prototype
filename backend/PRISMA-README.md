# 🎯 RÉSUMÉ PRISMA - Configuration XAMPP

## ⚡ Configuration Rapide (3 minutes)

### 1. Démarrer XAMPP MySQL
```
Ouvrir: C:\xampp\xampp-control.exe
Cliquer: Start (MySQL)
Status: Doit être vert ✅
```

### 2. Créer la base de données
**Windows PowerShell (Recommandé):**
```powershell
cd backend
.\setup.ps1
```

**Ou Windows CMD:**
```cmd
cd backend
setup.bat
```

**Ou Linux/macOS:**
```bash
cd backend
bash setup.sh
```

### 3. Démarrer le serveur
```bash
npm run start:dev
```

✅ **Terminé !** L'API est accessible sur http://localhost:3000

---

## 📋 Configuration Prisma

### Fichier `.env`
```env
DATABASE_URL="mysql://root:@localhost:3306/school_management"
```

**Points clés:**
- ✅ `root` = utilisateur XAMPP par défaut
- ✅ Pas de mot de passe (vide après `:`)
- ✅ `school_management` = base à créer
- ✅ `localhost:3306` = serveur MySQL standard

### Fichier `prisma/schema.prisma`
```prisma
datasource db {
  provider = "mysql"
  url      = env("DATABASE_URL")  # Lit depuis .env
}

generator client {
  provider = "prisma-client-js"
}
```

**Automatiquement:**
- ✅ Génère le client TypeScript
- ✅ Crée les migrations
- ✅ Gère le schéma
- ✅ Synchronise avec MySQL

### Fichier `src/prisma/prisma.service.ts`
```typescript
@Injectable()
export class PrismaService extends PrismaClient {
  async onModuleInit() {
    await this.$connect();  // Connexion auto
  }

  async onModuleDestroy() {
    await this.$disconnect();  // Déconnexion gracieuse
  }
}
```

**Automatise:**
- ✅ Connexion à MySQL
- ✅ Gestion du cycle de vie
- ✅ Intégration NestJS

---

## 🚀 Commandes Prisma Essentielles

| Commande | Fonction |
|----------|----------|
| `npx prisma generate` | Générer le client Prisma |
| `npx prisma migrate dev --name init` | Créer et appliquer migrations |
| `npx prisma migrate status` | Voir l'état des migrations |
| `npx prisma studio` | Interface graphique (localhost:5555) |
| `npx prisma db pull` | Importer schéma depuis BDD |
| `npx prisma migrate reset` | Reset complet (supprime données) |

---

## 📊 Modèles Prisma Configurés

```
School (école)
├── User (créateur, admin, prof, parent)
├── Class (classe/section)
├── Classroom (salle)
├── Subject (matière)
└── Announcement (communiqué)

User (professeur)
├── TeacherSubject (matières)
├── Grade (notes)
├── Schedule (emploi du temps)
└── Absence (absences)

Student (élève)
├── Grade (notes)
├── Absence (absences)
├── Payment (paiements)
└── User (parent)

Class/Classroom
├── ClassroomSubject (matières)
└── Student (élèves inscrits)

School Management
└── AdminAction (historique actions)
```

---

## ✅ Vérification

### ✓ Vérifier XAMPP MySQL
```bash
# Ou vérifier dans le Contrôle Panel XAMPP
netstat -ano | find "3306"
```
Doit afficher une ligne avec le port 3306 écoute

### ✓ Vérifier la base de données
```bash
"C:\xampp\mysql\bin\mysql" -u root
# Puis:
SHOW DATABASES;
# Doit afficher: school_management
```

### ✓ Vérifier Prisma Client
Les fichiers générés doivent exister:
```
node_modules/.prisma/client/
├── package.json
├── index.d.ts
├── schema.prisma
└── ... (autres fichiers générés)
```

### ✓ Tester la connexion
```bash
# Cela doit fonctionner sans erreurs:
npx prisma studio

# Ou simplement lancer le serveur:
npm run start:dev
```

---

## 📁 Fichiers de Configuration

```
backend/
├── .env                          ← Variables d'environnement
├── .env.example                  ← Template (à commiter)
├── prisma/
│   ├── schema.prisma            ← Schéma complet Prisma
│   └── migrations/              ← Historique des migrations
├── src/
│   └── prisma/
│       └── prisma.service.ts    ← Service NestJS
├── setup.bat                    ← Setup Windows CMD
├── setup.ps1                    ← Setup Windows PowerShell
├── setup.sh                     ← Setup Linux/macOS
├── setup-db.sql                 ← Création BDD SQL
├── SETUP-GUIDE.md               ← Guide détaillé
├── PRISMA-CHECKLIST.md          ← Checklist complète
└── README.md                    ← Infos générales

```

---

## 🔧 Configuration Base de Données

### Créée automatiquement
- **Nom:** `school_management`
- **Charset:** `utf8mb4` (Unicode moderne)
- **Collation:** `utf8mb4_unicode_ci` (Case-insensitive)
- **Moteur:** InnoDB (Transactions, FK)

### Qui crée quoi
- ✅ `setup-db.sql` → Crée la base (avec script)
- ✅ `prisma/schema.prisma` → Définit la structure
- ✅ `npx prisma migrate dev` → Crée les tables

### Vérifier la structure
```bash
npx prisma studio
```
Ouverture automatique de http://localhost:5555

---

## 🆘 Problèmes Courants

### ❌ "Can't reach database server"
**Cause:** XAMPP MySQL n'est pas démarré
```bash
# Solution: Lancer XAMPP MySQL
# Ou utiliser le script:
.\setup.ps1
```

### ❌ "Database does not exist"
**Cause:** Table `school_management` manquante
```bash
# Solution: Exécuter le script setup
.\setup.ps1

# Ou créer manuellement via phpMyAdmin
# http://localhost/phpmyadmin
```

### ❌ "Access denied for user 'root'"
**Cause:** Mauvais credentials dans .env
```bash
# Vérifier .env:
# DATABASE_URL="mysql://root:@localhost:3306/school_management"
#                           ↑    ↑
#                         user  password (vide pour XAMPP)
```

### ❌ "Port 3000 already in use"
**Cause:** Un autre service utilise le port
```bash
# Solution 1: Changer le port dans .env
PORT=3001

# Solution 2: Tuer le processus
netstat -ano | find "3000"
taskkill /PID <PID> /F
```

### ❌ "Migrations failed"
**Cause:** Schema.prisma mal configuré ou BDD inexistante
```bash
# Solution:
# 1. Vérifier que school_management existe
# 2. Vérifier DATABASE_URL dans .env
# 3. Réinitialiser si nécessaire:
npx prisma migrate reset
```

---

## 📞 Ressources

- **Prisma:** https://www.prisma.io/docs/
- **Prisma + MySQL:** https://www.prisma.io/docs/orm/reference/database-reference/connection-urls#mysql
- **XAMPP MySQL:** https://www.apachefriends.org/
- **NestJS:** https://docs.nestjs.com/

---

## 🎯 Procédure Complète (Pas à pas)

```bash
# 1. Naviguer dans le dossier backend
cd backend

# 2. Exécuter le script de configuration (Windows PowerShell)
.\setup.ps1

# 3. Ou manuellement:
npx prisma generate
npx prisma migrate dev --name init

# 4. Vérifier la BDD (optionnel)
npx prisma studio

# 5. Lancer le serveur
npm run start:dev

# 6. Tester l'API
# Ouvrir: http://localhost:3000/api

# 7. Pour les migrations futures
npx prisma migrate dev --name <nom_migration>
```

---

## ✨ Points Clés à Retenir

✅ **XAMPP par défaut**
  - User: `root`
  - Password: (vide)
  - Host: `localhost`
  - Port: `3306`

✅ **DATABASE_URL**
  - Format: `mysql://user:password@host:port/database`
  - Exemple: `mysql://root:@localhost:3306/school_management`
  
✅ **Prisma génère tout**
  - Client TypeScript
  - Migrations
  - Types
  - Gestion schéma

✅ **Scripts facilitent le setup**
  - `setup.ps1` (Windows PowerShell)
  - `setup.bat` (Windows CMD)
  - `setup.sh` (Linux/macOS)

✅ **Toutes les migrations dans git**
  - Historique complet
  - Reproduction exacte
  - Collaboration facilitée

---

**Prisma est configuré pour fonctionner directement avec XAMPP** ✅  
**Aucune modification requise - juste exécuter le script setup!**
