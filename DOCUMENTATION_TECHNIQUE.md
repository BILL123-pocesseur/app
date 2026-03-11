# 📘 Documentation Technique - Application Jean Piaget

## Table des Matières
1. [Architecture](#architecture)
2. [Modèles de Données](#modeles)
3. [Services](#services)
4. [Écrans](#ecrans)
5. [Base de Données](#database)
6. [API Backend](#api)
7. [Sécurité](#securite)
8. [Déploiement](#deploiement)

---

## 🏗️ Architecture {#architecture}

### Pattern Architectural
L'application suit une architecture **MVC** (Model-View-Controller) avec **Provider** pour la gestion d'état.

```
┌─────────────┐
│   View      │ ← Screens (UI)
│  (Flutter)  │
└──────┬──────┘
       │
       ↓
┌─────────────┐
│ Controller  │ ← Services
│ (Provider)  │
└──────┬──────┘
       │
       ↓
┌─────────────┐
│   Model     │ ← Data Models
│   (Dart)    │
└─────────────┘
```

### Structure des Dossiers

```
lib/
├── main.dart                 # Point d'entrée
├── models/                   # Modèles de données
│   └── user_model.dart      # Tous les modèles
├── services/                 # Logique métier
│   ├── auth_service.dart
│   ├── notes_service.dart
│   └── conduite_service.dart
└── screens/                  # Interfaces utilisateur
    ├── login_screen.dart
    ├── home_screen.dart
    ├── notes_screen.dart
    ├── conduite_screen.dart
    ├── bulletin_screen.dart
    ├── emploi_temps_screen.dart
    └── admin_screen.dart
```

---

## 📊 Modèles de Données {#modeles}

### User
```dart
class User {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String motDePasse;
  final UserRole role;
  final String? classe;
  final String? matricule;
}

enum UserRole {
  ELEVE,
  PROFESSEUR,
  ADMINISTRATEUR,
}
```

### Note
```dart
class Note {
  final String id;
  final String eleveId;
  final String matiereId;
  final double valeur;           // 0-20
  final double coefficient;
  final DateTime date;
  final String typeEvaluation;   // DS, Interrogation, DM, Oral, TP
  final String trimestre;        // Trimestre 1/2/3
}
```

### Matiere
```dart
class Matiere {
  final String id;
  final String nom;
  final double coefficient;
  final String professeurId;
}
```

### Punition
```dart
class Punition {
  final String id;
  final String eleveId;
  final String motif;
  final int heuresColle;
  final DateTime date;
  final String gravite;          // Légère, Moyenne, Grave
  final bool effectuee;
}
```

### Absence
```dart
class Absence {
  final String id;
  final String eleveId;
  final DateTime date;
  final String matiere;
  final bool justifiee;
  final String? motif;
}
```

### EmploiDuTemps
```dart
class EmploiDuTemps {
  final String id;
  final String classeId;
  final String jour;             // Lundi, Mardi, etc.
  final String heureDebut;       // Format HH:MM
  final String heureFin;
  final String matiereId;
  final String salleId;
  final String professeurId;
}
```

### Salle
```dart
class Salle {
  final String id;
  final String nom;
  final int capacite;
  final String type;             // Amphithéâtre, Salle, Labo, etc.
}
```

---

## ⚙️ Services {#services}

### AuthService

**Responsabilités**:
- Authentification des utilisateurs
- Gestion de la session
- CRUD utilisateurs

**Méthodes Principales**:
```dart
Future<bool> login(String email, String motDePasse)
Future<void> logout()
Future<bool> register(User user)
Future<List<User>> getAllUsers()
Future<List<User>> getUsersByRole(UserRole role)
Future<bool> updateUser(User user)
Future<bool> deleteUser(String userId)
```

### NotesService

**Responsabilités**:
- Gestion des notes
- Calcul des moyennes
- Gestion des matières

**Méthodes Principales**:
```dart
List<Note> getNotesByEleve(String eleveId)
List<Note> getNotesByMatiere(String eleveId, String matiereId)
double getMoyenneMatiere(String eleveId, String matiereId)
double getMoyenneGenerale(String eleveId, String trimestre)
Future<bool> addNote(Note note)
Future<bool> updateNote(Note note)
Future<bool> deleteNote(String noteId)
List<Matiere> getAllMatieres()
```

**Algorithme de Calcul de Moyenne**:
```
Moyenne Matière = Σ(note × coefficient) / Σ(coefficients)
Moyenne Générale = Σ(moyenne_matière × coef_matière) / Σ(coef_matières)
```

### ConduiteService

**Responsabilités**:
- Gestion des punitions
- Gestion des absences
- Calcul de la note de conduite
- Évaluation du niveau de conduite

**Méthodes Principales**:
```dart
List<Punition> getPunitionsByEleve(String eleveId)
List<Absence> getAbsencesByEleve(String eleveId)
int getTotalHeuresColle(String eleveId)
int getHeuresColleRestantes(String eleveId)
int getTotalAbsences(String eleveId)
int getAbsencesNonJustifiees(String eleveId)
String getNiveauConduite(String eleveId)
double getNoteConduite(String eleveId)
Future<bool> addPunition(Punition punition)
Future<bool> addAbsence(Absence absence)
Future<bool> justifierAbsence(String absenceId, String motif)
Future<bool> marquerColleEffectuee(String punitionId)
```

**Seuils de Conduite**:
```dart
SEUIL_HEURES_AVERTISSEMENT = 5
SEUIL_HEURES_BLAME = 10
SEUIL_HEURES_EXCLUSION = 15
SEUIL_ABSENCES_AVERTISSEMENT = 3
SEUIL_ABSENCES_CONVOCATION = 5
```

**Calcul Note de Conduite**:
```
Note = 20 - (heuresColle × 0.5) - (absencesNonJustifiees × 1.0)
Note minimale = 0
```

---

## 📱 Écrans {#ecrans}

### LoginScreen
- **Route**: `/`
- **Fonction**: Authentification
- **Widgets**: TextField, ElevatedButton
- **Validation**: Email et mot de passe requis

### HomeScreen
- **Route**: `/home`
- **Fonction**: Menu principal
- **Widgets**: GridView pour les modules
- **Navigation**: Vers tous les modules

### NotesScreen
- **Route**: `/notes`
- **Fonction**: Consultation et gestion des notes
- **Widgets**: DropdownButton (trimestre), ExpansionTile (matières)
- **Permissions**: 
  - Élèves: Lecture seule
  - Professeurs/Admins: Lecture + Écriture

### ConduiteScreen
- **Route**: `/conduite`
- **Fonction**: Suivi conduite et absences
- **Widgets**: TabBar (Punitions/Absences), Cards
- **Indicateurs**: Note de conduite, niveau, statistiques

### BulletinScreen
- **Route**: `/bulletin`
- **Fonction**: Visualisation des bulletins
- **Widgets**: Container avec sections
- **Actions**: Export PDF, Partage

### EmploiTempsScreen
- **Route**: `/emploi-temps`
- **Fonction**: Affichage emploi du temps
- **Widgets**: DataTable scrollable
- **Légende**: Code couleur par type de cours

### AdminScreen
- **Route**: `/admin`
- **Fonction**: Administration du système
- **Widgets**: TabBar (Utilisateurs/Matières/Stats)
- **Permissions**: Administrateurs uniquement
- **Statistiques**: Graphiques et tableaux de bord

---

## 🗄️ Base de Données {#database}

### Schéma MySQL (Production)

#### Table: users
```sql
CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    mot_de_passe VARCHAR(255) NOT NULL,
    role ENUM('ELEVE', 'PROFESSEUR', 'ADMINISTRATEUR') NOT NULL,
    classe VARCHAR(50),
    matricule VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

#### Table: matieres
```sql
CREATE TABLE matieres (
    id VARCHAR(36) PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    coefficient DECIMAL(3,1) NOT NULL,
    professeur_id VARCHAR(36),
    FOREIGN KEY (professeur_id) REFERENCES users(id)
);
```

#### Table: notes
```sql
CREATE TABLE notes (
    id VARCHAR(36) PRIMARY KEY,
    eleve_id VARCHAR(36) NOT NULL,
    matiere_id VARCHAR(36) NOT NULL,
    valeur DECIMAL(4,2) NOT NULL CHECK (valeur >= 0 AND valeur <= 20),
    coefficient DECIMAL(3,1) NOT NULL,
    date DATE NOT NULL,
    type_evaluation VARCHAR(50) NOT NULL,
    trimestre VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (eleve_id) REFERENCES users(id),
    FOREIGN KEY (matiere_id) REFERENCES matieres(id)
);
```

#### Table: punitions
```sql
CREATE TABLE punitions (
    id VARCHAR(36) PRIMARY KEY,
    eleve_id VARCHAR(36) NOT NULL,
    motif TEXT NOT NULL,
    heures_colle INT NOT NULL,
    date DATE NOT NULL,
    gravite ENUM('Légère', 'Moyenne', 'Grave') NOT NULL,
    effectuee BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (eleve_id) REFERENCES users(id)
);
```

#### Table: absences
```sql
CREATE TABLE absences (
    id VARCHAR(36) PRIMARY KEY,
    eleve_id VARCHAR(36) NOT NULL,
    date DATE NOT NULL,
    matiere VARCHAR(100) NOT NULL,
    justifiee BOOLEAN DEFAULT FALSE,
    motif TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (eleve_id) REFERENCES users(id)
);
```

#### Table: salles
```sql
CREATE TABLE salles (
    id VARCHAR(36) PRIMARY KEY,
    nom VARCHAR(50) NOT NULL,
    capacite INT NOT NULL,
    type VARCHAR(50) NOT NULL
);
```

#### Table: emploi_du_temps
```sql
CREATE TABLE emploi_du_temps (
    id VARCHAR(36) PRIMARY KEY,
    classe_id VARCHAR(36) NOT NULL,
    jour ENUM('Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi') NOT NULL,
    heure_debut TIME NOT NULL,
    heure_fin TIME NOT NULL,
    matiere_id VARCHAR(36) NOT NULL,
    salle_id VARCHAR(36) NOT NULL,
    professeur_id VARCHAR(36) NOT NULL,
    FOREIGN KEY (matiere_id) REFERENCES matieres(id),
    FOREIGN KEY (salle_id) REFERENCES salles(id),
    FOREIGN KEY (professeur_id) REFERENCES users(id)
);
```

### Indexes Recommandés
```sql
CREATE INDEX idx_notes_eleve ON notes(eleve_id);
CREATE INDEX idx_notes_matiere ON notes(matiere_id);
CREATE INDEX idx_notes_trimestre ON notes(trimestre);
CREATE INDEX idx_punitions_eleve ON punitions(eleve_id);
CREATE INDEX idx_absences_eleve ON absences(eleve_id);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_email ON users(email);
```

---

## 🔌 API Backend {#api}

### Authentification

**POST** `/api/auth/login`
```json
Request:
{
  "email": "user@example.com",
  "motDePasse": "password"
}

Response:
{
  "success": true,
  "token": "jwt_token_here",
  "user": {
    "id": "user_id",
    "nom": "Doe",
    "prenom": "John",
    "role": "ELEVE"
  }
}
```

**POST** `/api/auth/logout`
```json
Headers: Authorization: Bearer {token}

Response:
{
  "success": true,
  "message": "Déconnexion réussie"
}
```

### Gestion des Notes

**GET** `/api/notes/eleve/:id`
```json
Response:
{
  "success": true,
  "notes": [
    {
      "id": "note_id",
      "matiereId": "matiere_id",
      "valeur": 15.5,
      "coefficient": 2,
      "date": "2024-03-01",
      "typeEvaluation": "DS",
      "trimestre": "Trimestre 1"
    }
  ]
}
```

**POST** `/api/notes`
```json
Request:
{
  "eleveId": "eleve_id",
  "matiereId": "matiere_id",
  "valeur": 15.5,
  "coefficient": 2,
  "typeEvaluation": "DS",
  "trimestre": "Trimestre 1"
}

Response:
{
  "success": true,
  "note": {/* note créée */}
}
```

### Gestion de la Conduite

**GET** `/api/conduite/eleve/:id`
```json
Response:
{
  "success": true,
  "conduite": {
    "punitions": [/* liste */],
    "absences": [/* liste */],
    "noteConduite": 18.5,
    "niveauConduite": "Bon"
  }
}
```

**POST** `/api/punitions`
```json
Request:
{
  "eleveId": "eleve_id",
  "motif": "Retard",
  "heuresColle": 1,
  "gravite": "Légère"
}

Response:
{
  "success": true,
  "punition": {/* punition créée */}
}
```

### Bulletins

**GET** `/api/bulletins/eleve/:id/trimestre/:trimestre`
```json
Response:
{
  "success": true,
  "bulletin": {
    "eleve": {/* infos élève */},
    "notes": [/* notes par matière */],
    "moyenneGenerale": 14.5,
    "conduite": {/* infos conduite */},
    "appreciation": "Élève sérieux..."
  }
}
```

---

## 🔒 Sécurité {#securite}

### Authentification
- **JWT Tokens** pour les sessions
- **Expiration**: 24 heures
- **Refresh tokens**: 7 jours

### Hachage des Mots de Passe
```dart
import 'package:crypto/crypto.dart';

String hashPassword(String password) {
  var bytes = utf8.encode(password);
  var digest = sha256.convert(bytes);
  return digest.toString();
}
```

### Validation des Entrées
- Validation côté client ET serveur
- Sanitization des données
- Protection contre injection SQL
- Protection XSS

### Permissions
```dart
bool canAccessAdmin(User user) {
  return user.role == UserRole.ADMINISTRATEUR;
}

bool canModifyNote(User user, Note note) {
  return user.role == UserRole.PROFESSEUR || 
         user.role == UserRole.ADMINISTRATEUR;
}
```

### HTTPS
- Toutes les communications doivent utiliser HTTPS
- Certificat SSL/TLS valide

---

## 🚀 Déploiement {#deploiement}

### Build Android (APK)
```bash
flutter build apk --release
```

### Build Android (App Bundle)
```bash
flutter build appbundle --release
```

### Build iOS
```bash
flutter build ios --release
```

### Configuration Serveur Backend

#### Prérequis
- Apache 2.4+
- MySQL 8.0+
- PHP 8.0+ (si backend PHP)
- Node.js 18+ (si backend Node.js)

#### Variables d'Environnement
```env
DB_HOST=localhost
DB_PORT=3306
DB_NAME=jean_piaget_db
DB_USER=jean_piaget_user
DB_PASSWORD=secure_password

JWT_SECRET=your_secret_key
JWT_EXPIRATION=24h

API_PORT=3000
API_URL=https://api.jeanpiaget.com
```

### Monitoring
- Logs d'erreurs
- Métriques de performance
- Alertes système

---

**Version**: 1.0.0
**Dernière mise à jour**: Mars 2026
**Développeur**: Claude (Anthropic)
