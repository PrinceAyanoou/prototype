# Mobile App - Système de Gestion Scolaire

## Technologies
- **Framework**: Flutter
- **State Management**: Provider
- **HTTP Client**: http package
- **UI/UX**: Material Design 3, Google Fonts

## Installation

### Prérequis
- Flutter SDK (v3.0+)
- Android Studio / Xcode
- Un éditeur (VS Code recommandé)

### Étapes d'installation

1. **Installer les dépendances**
```bash
cd mobile_app
flutter pub get
```

2. **Configurer l'URL de l'API**
Modifiez l'URL dans `lib/utils/constants.dart` :
```dart
// Pour émulateur Android
static const String baseUrl = 'http://10.0.2.2:3000/api';

// Pour appareil physique (remplacez par l'IP de votre machine)
static const String baseUrl = 'http://192.168.1.X:3000/api';
```

3. **Lancer l'application**
```bash
flutter run
```

## Structure du projet

```
mobile_app/
├── lib/
│   ├── main.dart                   # Point d'entrée
│   ├── models/                     # Modèles de données
│   │   ├── user_model.dart
│   │   └── school_model.dart
│   ├── providers/                  # State Management
│   │   ├── auth_provider.dart
│   │   ├── school_provider.dart
│   │   ├── student_provider.dart
│   │   ├── classroom_provider.dart
│   │   └── grade_provider.dart
│   ├── screens/                    # Écrans de l'app
│   │   ├── welcome_screen.dart
│   │   ├── auth/
│   │   │   ├── academy_login_screen.dart
│   │   │   ├── parent_login_screen.dart
│   │   │   ├── school_registration_screen.dart
│   │   │   └── access_academy_screen.dart
│   │   └── dashboards/
│   │       ├── creator_dashboard.dart
│   │       ├── admin_dashboard.dart
│   │       ├── professor_dashboard.dart
│   │       └── parent_dashboard.dart
│   ├── services/                   # Services API
│   │   └── api_service.dart
│   ├── utils/                      # Utilitaires
│   │   ├── constants.dart
│   │   ├── theme.dart
│   │   └── helpers.dart
│   └── widgets/                    # Widgets réutilisables
│       ├── custom_text_field.dart
│       ├── gradient_button.dart
│       └── stat_card.dart
└── pubspec.yaml
```

## Fonctionnalités

### Authentification
- ✅ Inscription d'une école
- ✅ Connexion Académie (Créateur, Admin, Professeur)
- ✅ Connexion Parent
- ✅ Vérification du code école
- ✅ Gestion des sessions JWT

### Dashboards

#### Dashboard Créateur
- Vue d'ensemble des statistiques de l'école
- Gestion complète de l'école
- Gestion des classes et salles
- Gestion des professeurs et admins
- Création de communiqués
- Suivi des absences
- Gestion de la scolarité

#### Dashboard Admin
- Statistiques de l'école
- Gestion des professeurs
- Gestion des classes et salles
- Inscription des élèves
- Création de communiqués
- Suivi des absences
- Gestion de la scolarité

#### Dashboard Professeur
- Vue de mes salles de classe
- Ajout de notes
- Signalement d'absences
- Consultation des communiqués
- Emploi du temps

#### Dashboard Parent
- Liste de mes enfants
- Profil de chaque enfant
- Consultation des notes
- Suivi des absences
- État de la scolarité
- Emploi du temps
- Consultation des communiqués

## Design

L'application utilise un design moderne avec :
- **Couleur principale** : Violet (#6C63FF)
- **Couleur secondaire** : Vert (#4CAF50)
- **Police** : Poppins (Google Fonts)
- **Style** : Material Design 3
- **Dégradés** pour les boutons et headers
- **Cards** avec ombres douces
- **Animations** fluides

## State Management

L'application utilise **Provider** pour gérer l'état :
- `AuthProvider` : Authentification et utilisateur
- `SchoolProvider` : Données de l'école
- `StudentProvider` : Données des élèves
- `ClassroomProvider` : Données des salles
- `GradeProvider` : Données des notes

## API Integration

Tous les appels API sont centralisés dans `ApiService` :
- Gestion automatique des headers JWT
- Gestion des erreurs réseau
- Support des méthodes GET, POST, PUT, DELETE

## Thème et Style

Le thème est défini dans `lib/utils/theme.dart` :
```dart
// Couleurs
AppTheme.primaryColor
AppTheme.secondaryColor
AppTheme.backgroundColor

// Gradients
AppTheme.primaryGradient
AppTheme.secondaryGradient

// Styles personnalisés
AppStyles.cardShadow
AppStyles.gradientCard
AppStyles.whiteCard
```

## Helpers

Des fonctions utilitaires sont disponibles dans `lib/utils/helpers.dart` :
```dart
AppHelpers.showSnackBar()
AppHelpers.showLoadingDialog()
AppHelpers.formatDate()
AppHelpers.formatAmount()
AppHelpers.isValidEmail()
AppHelpers.getRoleColor()
AppHelpers.getRoleIcon()
```

## Build & Déploiement

### Android
```bash
flutter build apk --release
# ou
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## À développer

Les écrans suivants peuvent être développés :
- Détails de l'école
- Liste et détails des classes
- Liste et détails des salles
- Gestion des professeurs
- Inscription des élèves
- Ajout de notes (formulaire)
- Signalement d'absence (formulaire)
- Liste des communiqués
- Création de communiqué
- Emploi du temps (vue calendrier)
- Gestion des paiements
- Profil utilisateur

## Tests

```bash
# Lancer les tests
flutter test

# Test de widget
flutter test test/widget_test.dart
```

## Dépendances principales

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1          # State management
  http: ^1.2.0              # API calls
  google_fonts: ^6.1.0      # Polices
  shared_preferences: ^2.2.2 # Stockage local
  intl: ^0.19.0             # Internationalisation
```

## Commandes utiles

```bash
# Vérifier les problèmes
flutter doctor

# Nettoyer le projet
flutter clean

# Obtenir les dépendances
flutter pub get

# Lancer en mode debug
flutter run

# Lancer en mode release
flutter run --release

# Builder l'APK
flutter build apk
```

## Personnalisation

### Changer la couleur principale
Dans `lib/utils/theme.dart` :
```dart
static const Color primaryColor = Color(0xFF6C63FF); // Votre couleur
```

### Ajouter une nouvelle route
1. Créer l'écran dans `lib/screens/`
2. L'importer dans le fichier parent
3. Naviguer avec :
```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => YourScreen()),
);
```

### Ajouter un nouveau provider
1. Créer le fichier dans `lib/providers/`
2. Étendre `ChangeNotifier`
3. L'ajouter dans `main.dart` :
```dart
ChangeNotifierProvider(create: (_) => YourProvider()),
```

## Support

Pour toute question ou problème, consultez la documentation Flutter :
- [Flutter Documentation](https://docs.flutter.dev/)
- [Provider Documentation](https://pub.dev/packages/provider)
