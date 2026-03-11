# Application Jean Piaget - Système de Gestion Scolaire

## 📱 Présentation

Application mobile développée en **Flutter/Dart** pour le lycée Jean Piaget. Cette application permet la gestion complète des notes, de la conduite, des bulletins et des emplois du temps.

## ✨ Fonctionnalités Principales

### 1. Gestion des Utilisateurs
- ✅ Authentification sécurisée
- ✅ 3 types de comptes : Élève, Professeur, Administrateur
- ✅ Gestion des profils utilisateurs
- ✅ Attribution de rôles et permissions

### 2. Cahier de Notes
- ✅ Enregistrement des notes par matière
- ✅ Calcul automatique des moyennes
- ✅ Visualisation par trimestre
- ✅ Coefficients personnalisables
- ✅ Différents types d'évaluations (DS, Interrogation, DM, Oral, TP)

### 3. Cahier de Conduite
- ✅ Enregistrement des punitions
- ✅ Gestion des heures de colle
- ✅ Suivi des absences (justifiées/non justifiées)
- ✅ Calcul automatique de la note de conduite
- ✅ Niveaux de conduite (Bon, À surveiller, Moyen, Critique)
- ✅ Seuils d'avertissement configurables

### 4. Bulletins Scolaires
- ✅ Génération automatique des bulletins
- ✅ Vue complète par trimestre
- ✅ Résultats scolaires détaillés
- ✅ Section vie scolaire et conduite
- ✅ Appréciations générales
- ✅ Export PDF (en développement)

### 5. Emploi du Temps
- ✅ Affichage complet de la semaine
- ✅ Information par cours (matière, salle, professeur)
- ✅ Vue tableau optimisée
- ✅ Légende colorée
- ✅ Export PDF (en développement)

### 6. Administration
- ✅ Gestion des utilisateurs
- ✅ Gestion des matières
- ✅ Statistiques générales
- ✅ Tableau de bord administrateur
- ✅ Analyse des performances par classe

## 🏗️ Architecture du Projet

```
jean_piaget_app/
├── main.dart                      # Point d'entrée de l'application
├── models/
│   └── user_model.dart           # Modèles de données (User, Note, Matiere, etc.)
├── services/
│   ├── auth_service.dart         # Service d'authentification
│   ├── notes_service.dart        # Service de gestion des notes
│   └── conduite_service.dart     # Service de gestion de la conduite
├── screens/
│   ├── login_screen.dart         # Écran de connexion
│   ├── home_screen.dart          # Écran d'accueil
│   ├── notes_screen.dart         # Écran des notes
│   ├── conduite_screen.dart      # Écran de conduite
│   ├── bulletin_screen.dart      # Écran des bulletins
│   ├── emploi_temps_screen.dart  # Écran emploi du temps
│   └── admin_screen.dart         # Écran d'administration
└── pubspec.yaml                  # Configuration du projet
```

## 🎨 Design & Interface

### Palette de Couleurs
- **Primaire**: #1565C0 (Bleu)
- **Secondaire**: #0D47A1 (Bleu foncé)
- **Succès**: #4CAF50 (Vert)
- **Avertissement**: #FFC107 (Jaune)
- **Danger**: #F44336 (Rouge)
- **Background**: #F5F5F5 (Gris clair)

### Typographie
- Police principale: **Outfit** (Google Fonts)
- Design moderne et professionnel
- Excellente lisibilité sur mobile

## 👥 Comptes de Démonstration

### Administrateur
- **Email**: admin@jeanpiaget.com
- **Mot de passe**: admin123
- **Accès**: Toutes les fonctionnalités + Administration

### Professeur
- **Email**: marie.dupont@jeanpiaget.com
- **Mot de passe**: prof123
- **Accès**: Gestion des notes et de la conduite

### Élève
- **Email**: jean.martin@eleve.jeanpiaget.com
- **Mot de passe**: eleve123
- **Accès**: Consultation des notes, conduite et bulletins

## 🚀 Installation et Démarrage

### Prérequis
- Flutter SDK (version 3.0.0 ou supérieure)
- Dart SDK
- Android Studio ou VS Code
- Émulateur Android/iOS ou appareil physique

### Étapes d'installation

1. **Cloner le projet**
```bash
git clone <url-du-repo>
cd jean_piaget_app
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Vérifier l'installation**
```bash
flutter doctor
```

4. **Lancer l'application**
```bash
flutter run
```

## 📦 Dépendances

- **flutter**: SDK principal
- **google_fonts**: 6.1.0 - Polices personnalisées
- **provider**: 6.1.1 - Gestion d'état
- **intl**: 0.19.0 - Internationalisation et formats

## 🔧 Configuration Technique

### Base de Données
- **Type**: SQLite (prévue) / MySQL (production)
- **ORM**: À configurer selon le backend
- **Mode actuel**: Données en mémoire pour démonstration

### API Backend
L'application est prête pour l'intégration avec un backend REST API.
Les services utilisent actuellement des données simulées.

Points d'intégration prévus:
- `/api/auth/login` - Authentification
- `/api/users` - Gestion des utilisateurs
- `/api/notes` - Gestion des notes
- `/api/conduite` - Gestion de la conduite
- `/api/bulletins` - Génération des bulletins
- `/api/emploi-temps` - Emplois du temps

## 📱 Plateformes Supportées

- ✅ Android (API 21+)
- ✅ iOS (iOS 12+)
- ⏳ Web (en cours)
- ⏳ Desktop (Windows, macOS, Linux)

## 🎯 Prochaines Fonctionnalités

### Version 1.1
- [ ] Export PDF des bulletins
- [ ] Export PDF des emplois du temps
- [ ] Notifications push
- [ ] Mode hors ligne
- [ ] Synchronisation automatique

### Version 1.2
- [ ] Messagerie interne
- [ ] Paiement des frais scolaires
- [ ] Bibliothèque numérique
- [ ] Calendrier des événements
- [ ] Forums de discussion

### Version 2.0
- [ ] Visioconférence intégrée
- [ ] Cours en ligne
- [ ] Devoirs numériques
- [ ] Correction automatique
- [ ] Intelligence artificielle pour recommandations

## 🔒 Sécurité

- Authentification sécurisée
- Validation des entrées utilisateur
- Séparation des rôles et permissions
- Protection des données sensibles
- Chiffrement prévu pour la production

## 📄 Licence

Ce projet est développé pour le lycée Jean Piaget.
Tous droits réservés © 2024-2025

## 👨‍💻 Support et Contact

Pour toute question ou support technique:
- Email: support@jeanpiaget.com
- Tél: +229 XX XX XX XX
- Adresse: Cotonou, Bénin

## 🙏 Crédits

Développé avec ❤️ en Flutter/Dart pour le lycée Jean Piaget

---

**Version**: 1.0.0
**Date**: Mars 2026
**Langage**: Dart avec Flutter Framework
