# 🎓 Système de Gestion Scolaire

Une application moderne de gestion scolaire complète avec backend NestJS et frontend Flutter.

## 📋 Vue d'ensemble

Ce système permet aux écoles de gérer efficacement :
- 📚 Classes et salles de classe
- 👨‍🏫 Professeurs et administrateurs
- 👨‍🎓 Élèves et inscriptions
- 📝 Notes et évaluations
- 📅 Emplois du temps
- 💰 Paiements de scolarité
- 📢 Communiqués
- ⏰ Absences

## 🏗️ Architecture

### Backend (NestJS + Prisma + MySQL)
- **Framework** : NestJS
- **ORM** : Prisma
- **Base de données** : MySQL/MariaDB (via XAMPP)
- **Authentification** : JWT

### Frontend (Flutter)
- **Framework** : Flutter
- **State Management** : Provider
- **Design** : Material Design 3

## 🚀 Installation rapide

### Prérequis
- Node.js (v18+)
- Flutter SDK (v3.0+)
- XAMPP (MySQL/MariaDB)
- VS Code ou Android Studio

### 1. Configuration du Backend

```bash
# Aller dans le dossier backend
cd backend

# Installer les dépendances
npm install

# Configurer l'environnement
cp .env.example .env

# Démarrer MySQL dans XAMPP
# Créer une base de données 'school_management'

# Initialiser Prisma
npx prisma generate
npx prisma migrate dev --name init

# Lancer le serveur
npm run start:dev
```

Le backend sera accessible sur `http://localhost:3000/api`

### 2. Configuration du Frontend

```bash
# Aller dans le dossier mobile_app
cd mobile_app

# Installer les dépendances
flutter pub get

# Configurer l'URL de l'API dans lib/utils/constants.dart

# Lancer l'application
flutter run
```

## 📱 Captures d'écran

L'application propose différents espaces selon les rôles :

### Espace Académie
- **Créateur** : Accès complet à toutes les fonctionnalités
- **Admin** : Gestion des classes, profs, élèves, scolarité
- **Professeur** : Gestion des notes et absences

### Espace Parent
- Suivi de la scolarité des enfants
- Consultation des notes et absences
- Paiement de la scolarité

## 🎯 Fonctionnalités principales

### Pour les Créateurs/Admins
- ✅ Inscription de l'école avec code unique
- ✅ Gestion des utilisateurs (admins, professeurs)
- ✅ Création et gestion des classes
- ✅ Création et gestion des salles
- ✅ Inscription des élèves
- ✅ Définition des méthodes d'évaluation
- ✅ Gestion des matières
- ✅ Création d'emplois du temps
- ✅ Suivi de la scolarité
- ✅ Création de communiqués
- ✅ Historique des actions admin

### Pour les Professeurs
- ✅ Consultation des salles assignées
- ✅ Ajout et modification de notes
- ✅ Signalement d'absences
- ✅ Consultation de l'emploi du temps
- ✅ Consultation des communiqués

### Pour les Parents
- ✅ Consultation des informations des enfants
- ✅ Consultation des notes par matière
- ✅ Suivi des absences
- ✅ État de la scolarité
- ✅ Consultation de l'emploi du temps
- ✅ Consultation des communiqués

## 🗂️ Structure du projet

```
Prototype/
├── backend/                    # API NestJS
│   ├── prisma/
│   │   └── schema.prisma      # Schéma de base de données
│   ├── src/
│   │   ├── auth/              # Authentification
│   │   ├── school/            # Gestion écoles
│   │   ├── user/              # Gestion utilisateurs
│   │   ├── class/             # Gestion classes
│   │   ├── classroom/         # Gestion salles
│   │   ├── student/           # Gestion élèves
│   │   ├── grade/             # Gestion notes
│   │   ├── absence/           # Gestion absences
│   │   ├── announcement/      # Communiqués
│   │   ├── payment/           # Paiements
│   │   ├── schedule/          # Emplois du temps
│   │   └── ...
│   └── README.md
│
├── mobile_app/                # Application Flutter
│   ├── lib/
│   │   ├── models/           # Modèles de données
│   │   ├── providers/        # State management
│   │   ├── screens/          # Écrans UI
│   │   ├── services/         # API services
│   │   ├── utils/            # Utilitaires
│   │   └── widgets/          # Composants réutilisables
│   └── README.md
│
└── README.md                 # Ce fichier
```

## 🔐 Rôles et Permissions

### Créateur
- ✨ Accès complet à toutes les fonctionnalités
- 👥 Gestion des administrateurs
- 🏫 Modification des informations de l'école

### Admin
- 👨‍🏫 Gestion des professeurs
- 📚 Gestion des classes et salles
- 👨‍🎓 Inscription des élèves
- 💰 Gestion de la scolarité

### Professeur
- 📖 Accès aux salles assignées (lecture)
- ✏️ Ajout et modification des notes (matières assignées)
- ⏰ Signalement des absences
- 📅 Consultation des emplois du temps

### Parent
- 👶 Consultation des informations des enfants
- 📊 Consultation des notes et absences
- 💳 Consultation de la scolarité
- 📅 Consultation des emplois du temps

## 🎨 Design

L'application utilise un design moderne avec :
- **Thème** : Material Design 3
- **Couleurs** : Violet principal, vert secondaire
- **Typography** : Poppins (Google Fonts)
- **Style** : Cards, gradients, animations fluides

## 📊 Base de données

Le schéma Prisma comprend :
- `School` : Écoles
- `User` : Utilisateurs (tous rôles)
- `Class` : Classes
- `Classroom` : Salles (variantes de classes)
- `Student` : Élèves
- `Subject` : Matières
- `Grade` : Notes
- `Absence` : Absences
- `Schedule` : Emplois du temps
- `Payment` : Paiements
- `Announcement` : Communiqués
- `AdminAction` : Historique actions

## 🔧 Configuration

### Backend (.env)
```env
DATABASE_URL="mysql://root:@localhost:3306/school_management"
JWT_SECRET="your-secret-key"
JWT_EXPIRES_IN="7d"
PORT=3000
```

### Frontend (constants.dart)
```dart
static const String baseUrl = 'http://10.0.2.2:3000/api'; // Android Emulator
// ou
static const String baseUrl = 'http://localhost:3000/api'; // iOS Simulator
// ou
static const String baseUrl = 'http://192.168.1.X:3000/api'; // Appareil physique
```

## 📚 Documentation

- [Documentation Backend](./backend/README.md)
- [Documentation Frontend](./mobile_app/README.md)

## 🧪 Tests

### Backend
```bash
cd backend
npm test
```

### Frontend
```bash
cd mobile_app
flutter test
```

## 🏗️ Build

### Backend (Production)
```bash
cd backend
npm run build
npm run start:prod
```

### Frontend (APK Android)
```bash
cd mobile_app
flutter build apk --release
```

## 🤝 Contribution

Ce projet est un prototype. Pour contribuer :
1. Fork le projet
2. Créer une branche (`git checkout -b feature/AmazingFeature`)
3. Commit les changements (`git commit -m 'Add AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request

## 📝 License

Ce projet est sous licence MIT.

## 🎯 Roadmap

### Phase 1 (Actuel)
- ✅ Architecture backend complète
- ✅ Authentification et autorisation
- ✅ Interfaces Flutter de base
- ✅ Dashboards par rôle

### Phase 2 (À venir)
- 🔄 Écrans de gestion complète
- 🔄 Système de notifications
- 🔄 Upload d'images
- 🔄 Génération de rapports PDF
- 🔄 Statistiques avancées

### Phase 3 (Future)
- 📱 Version web responsive
- 🔔 Notifications push
- 💬 Messagerie intégrée
- 📊 Tableaux de bord analytiques
- 🌐 Multi-langue

## 🐛 Problèmes connus

- Le système de notifications n'est pas encore implémenté
- L'upload d'images nécessite une configuration supplémentaire
- Les PDF ne sont pas encore générés

## 💡 Support

Pour toute question :
- Consultez la documentation
- Ouvrez une issue sur GitHub
- Contactez l'équipe de développement

## 🙏 Remerciements

- NestJS pour le framework backend
- Flutter pour le framework mobile
- Prisma pour l'ORM
- La communauté open-source

---

Développé avec ❤️ pour moderniser la gestion scolaire
