# Backend - Système de Gestion Scolaire

## Technologies
- **Framework**: NestJS
- **ORM**: Prisma
- **Base de données**: MySQL/MariaDB
- **Authentification**: JWT

## Installation

### Prérequis
- Node.js (v18+)
- XAMPP (pour MySQL/MariaDB)
- npm ou yarn

### Étapes d'installation

1. **Installer les dépendances**
```bash
cd backend
npm install
```

2. **Configurer la base de données**
- Démarrer XAMPP et lancer MySQL
- Créer une base de données nommée `school_management`
- Copier `.env.example` vers `.env`
- Modifier l'URL de connexion dans `.env` si nécessaire

3. **Initialiser Prisma**
```bash
npx prisma generate
npx prisma migrate dev --name init
```

4. **Démarrer le serveur**
```bash
npm run start:dev
```

Le serveur sera disponible sur `http://localhost:3000/api`

## Structure du projet

```
backend/
├── prisma/
│   └── schema.prisma          # Schéma de base de données
├── src/
│   ├── auth/                  # Authentification et autorisation
│   ├── school/                # Gestion des écoles
│   ├── user/                  # Gestion des utilisateurs (Admin, Prof)
│   ├── class/                 # Gestion des classes
│   ├── classroom/             # Gestion des salles
│   ├── student/               # Gestion des élèves
│   ├── subject/               # Gestion des matières
│   ├── grade/                 # Gestion des notes
│   ├── absence/               # Gestion des absences
│   ├── announcement/          # Communiqués
│   ├── payment/               # Scolarité/paiements
│   ├── schedule/              # Emplois du temps
│   ├── statistics/            # Statistiques
│   └── prisma/                # Service Prisma
├── .env                       # Variables d'environnement
└── package.json
```

## API Endpoints

### Authentification
- `POST /api/auth/register-school` - Inscription d'une école
- `POST /api/auth/complete-registration/:schoolId` - Compléter l'inscription
- `POST /api/auth/login/academy` - Connexion académie
- `POST /api/auth/login/parent` - Connexion parent
- `GET /api/auth/verify-school/:schoolCode` - Vérifier code école

### Écoles
- `GET /api/school/info` - Informations de l'école
- `PUT /api/school/info` - Modifier l'école
- `GET /api/school/statistics` - Statistiques

### Utilisateurs
- `POST /api/users/admin` - Créer un admin
- `POST /api/users/professor` - Créer un professeur
- `GET /api/users/professors` - Liste des professeurs
- `GET /api/users/admins` - Liste des admins
- `GET /api/users/profile` - Profil utilisateur

### Classes & Salles
- `POST /api/classes` - Créer une classe
- `GET /api/classes` - Liste des classes
- `POST /api/classrooms` - Créer une salle
- `GET /api/classrooms` - Liste des salles
- `GET /api/classrooms/my-classrooms` - Mes salles (professeur)

### Élèves
- `POST /api/students/enroll` - Inscrire un élève
- `GET /api/students/search?q=...` - Rechercher un élève
- `GET /api/students/my-children` - Mes enfants (parent)

### Notes
- `POST /api/grades` - Ajouter des notes
- `GET /api/grades/classroom/:id` - Notes par salle
- `GET /api/grades/student/:id` - Notes d'un élève

### Absences
- `POST /api/absences` - Signaler une absence
- `GET /api/absences` - Toutes les absences
- `GET /api/absences/student/:id` - Absences d'un élève

### Communiqués
- `POST /api/announcements` - Créer un communiqué
- `GET /api/announcements` - Liste des communiqués

### Paiements
- `POST /api/payments` - Enregistrer un paiement
- `GET /api/payments/student/:id` - Paiements d'un élève
- `GET /api/payments/unpaid` - Élèves impayés

### Emplois du temps
- `POST /api/schedules` - Créer un horaire
- `GET /api/schedules/classroom/:id` - Emploi du temps d'une salle
- `GET /api/schedules/my-schedule` - Mon emploi du temps (prof)

## Rôles et Permissions

### CREATOR
- Accès complet à toutes les fonctionnalités
- Gestion des administrateurs
- Modification des informations de l'école

### ADMIN
- Gestion des professeurs
- Gestion des classes et salles
- Inscription des élèves
- Gestion de la scolarité

### PROFESSOR
- Accès aux salles assignées (lecture)
- Ajout et modification des notes
- Signalement des absences
- Consultation des emplois du temps

### PARENT
- Consultation des informations des enfants
- Consultation des notes et absences
- Consultation de la scolarité
- Consultation des emplois du temps

## Sécurité
- Authentification JWT
- Hachage bcrypt des mots de passe
- Validation des données avec class-validator
- Guards de rôles pour protéger les routes

## Base de données
Le schéma Prisma comprend:
- Écoles (School)
- Utilisateurs (User)
- Classes (Class)
- Salles (Classroom)
- Élèves (Student)
- Matières (Subject)
- Notes (Grade)
- Absences (Absence)
- Paiements (Payment)
- Emplois du temps (Schedule)
- Communiqués (Announcement)
- Actions Admin (AdminAction)

## Commandes utiles

```bash
# Générer le client Prisma
npx prisma generate

# Créer une migration
npx prisma migrate dev --name nom_migration

# Ouvrir Prisma Studio
npx prisma studio

# Build production
npm run build

# Démarrer en production
npm run start:prod
```
