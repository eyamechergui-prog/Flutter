 ContactsApp — Application de gestion des contacts

Présentation du projet

ContactsApp est une application de gestion des contacts développée avec Flutter et FastAPI dans le cadre d'un projet académique à l'ISGB.

L'application permet aux utilisateurs de créer un compte, de s'authentifier et de gérer leurs contacts personnels à travers une interface ergonomique, sécurisée et multilingue.

   Fonctionnalités principales

- Inscription et connexion des utilisateurs.
- Authentification sécurisée par JWT.
- Hachage des mots de passe avec bcrypt.
- Gestion des sessions et expiration des jetons.
- Ajout, consultation, modification et suppression des contacts.
- Recherche instantanée des contacts.
- Validation des formulaires.
- Isolation des contacts par utilisateur.
- Internationalisation en français et en arabe.
- Prise en charge de l'affichage RTL.
- Gestion d'état avec Provider.
- Communication avec une API REST.
- Stockage des données avec SQLite.
- Génération d'un APK Android Release.

## Technologies utilisées

| Technologie | Utilisation |
|---|---|
| Flutter 3.47.7 | Développement multiplateforme |
| Dart 3.13.5 | Langage de programmation frontend |
| Python | Langage de programmation backend |
| FastAPI | Développement de l'API REST |
| SQLAlchemy | Mapping objet-relationnel (ORM) |
| SQLite | Stockage des données |
| Pydantic | Validation des données |
| Provider | Gestion d'état |
| JWT | Authentification |
| bcrypt | Hachage des mots de passe |
| Flutter Secure Storage | Stockage sécurisé des jetons |
| Flutter Localizations | Internationalisation |
| Git et GitHub | Gestion de versions |
| Gradle | Compilation Android |

## Architecture du projet

L'application repose sur une architecture en couches permettant de séparer les interfaces graphiques, la logique métier, l'accès aux données et les services de sécurité.

```text
Frontend Flutter
       |
       v
Provider / Gestion d'état
       |
       v
Repository / Services HTTP
       |
       v
API REST FastAPI
       |
       v
SQLAlchemy ORM
       |
       v
Base de données SQLite
```

Les échanges entre Flutter et FastAPI s'effectuent au format JSON via des requêtes HTTP. Les routes protégées nécessitent un jeton JWT valide.

## Structure du dépôt

```text
Flutter/
├── TP2_Authentification_Contacts/
│   ├── android/
│   ├── lib/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── repositories/
│   │   ├── screens/
│   │   ├── services/
│   │   ├── widgets/
│   │   ├── utils/
│   │   ├── l10n/
│   │   └── main.dart
│   ├── test/
│   ├── web/
│   └── pubspec.yaml
├── backend/
│   ├── database.py
│   ├── main.py
│   ├── models.py
│   ├── schemas.py
│   ├── security.py
│   ├── migrate_db.py
│   └── requirements.txt
├── tp2Flutter/
└── README.md
```

## Modèle de données

La base de données contient deux tables principales.

### Table users

| Attribut | Description |
|---|---|
| id | Identifiant unique |
| nom | Nom de l'utilisateur |
| prenom | Prénom de l'utilisateur |
| email | Adresse email unique |
| password_hash | Mot de passe haché |

### Table persons

| Attribut | Description |
|---|---|
| id | Identifiant unique du contact |
| nom | Nom du contact |
| prenom | Prénom du contact |
| telephone | Numéro de téléphone |
| owner_id | Identifiant du propriétaire |

La relation entre les deux tables est de type One-to-Many (1:N). Un utilisateur peut posséder plusieurs contacts.

## API REST

| Méthode | Endpoint | Description | JWT requis |
|---|---|---|---|
| GET | / | Vérifier le fonctionnement de l'API | Non |
| POST | /register | Créer un compte | Non |
| POST | /login | Authentifier un utilisateur | Non |
| GET | /personnes | Récupérer ses contacts | Oui |
| GET | /personnes/{id} | Consulter un contact | Oui |
| POST | /personnes | Ajouter un contact | Oui |
| PUT | /personnes/{id} | Modifier un contact | Oui |
| DELETE | /personnes/{id} | Supprimer un contact | Oui |

## Sécurité

La sécurité de l'application repose sur plusieurs mécanismes :

- Hachage des mots de passe avec bcrypt.
- Signature des JWT avec l'algorithme HS256.
- Durée de validité des jetons de 60 minutes.
- Stockage sécurisé des jetons côté Flutter.
- Protection des routes API.
- Gestion des réponses HTTP 401.
- Redirection vers la connexion après expiration du jeton lors d'une requête.
- Vérification du propriétaire pour chaque opération CRUD.
- Conservation de la clé secrète dans un fichier `.env` exclu de Git.

## Installation et exécution

### Prérequis

- Flutter SDK
- Python
- Git
- Google Chrome
- Android Studio pour la compilation Android

### 1. Cloner le dépôt

```bash
git clone https://github.com/eyamechergui-prog/Flutter.git
cd Flutter
```

### 2. Configurer le backend

```bash
cd backend
python -m venv .venv
```

Activer l'environnement virtuel sous Windows avec Git Bash :

```bash
source .venv/Scripts/activate
```

Installer les dépendances :

```bash
python -m pip install -r requirements.txt
```

Générer une clé secrète locale :

```bash
python -c "from pathlib import Path; import secrets; p=Path('.env'); p.write_text('JWT_SECRET='+secrets.token_hex(32)+'\n') if not p.exists() else None"
```

Démarrer FastAPI :

```bash
python -m uvicorn main:app --host 127.0.0.1 --port 8000
```

La documentation interactive Swagger est accessible à l'adresse :

http://127.0.0.1:8000/docs

La base SQLite est créée automatiquement au premier démarrage. Pour une ancienne base nécessitant une migration, utiliser le script `migrate_db.py` après avoir arrêté le serveur.

### 3. Configurer le frontend

Dans un deuxième terminal, depuis la racine du dépôt :

```bash
cd TP2_Authentification_Contacts
flutter pub get
flutter gen-l10n
```

### 4. Exécuter l'application

```bash
flutter run -d chrome --web-port=8085
```

L'application nécessite que le backend FastAPI soit actif sur le port 8000.

## Internationalisation

L'application prend en charge deux langues :

- Français : affichage de gauche à droite (LTR).
- Arabe : affichage de droite à gauche (RTL).

Le changement de langue est géré dynamiquement avec Provider et les fichiers ARB.

## Tests et qualité du code

Les tests automatisés couvrent notamment :

- Le modèle Contact.
- La validation des formulaires.
- Les composants graphiques.
- La gestion d'état avec Provider.
- L'affichage de la page de connexion.

Exécution des tests :

```bash
flutter test
```

Analyse statique :

```bash
flutter analyze
```

### Résultats obtenus

| Indicateur | Résultat |
|---|---|
| Tests automatisés | 30 |
| Tests réussis | 30 |
| Tests échoués | 0 |
| Taux de réussite | 100 % |
| Problèmes détectés par Flutter Analyze | 0 |

## Compilation Android

La configuration Gradle permet de générer un APK Release avec une clé de signature personnalisée.

Après avoir configuré un Keystore et le fichier local `android/key.properties`, exécuter :

```bash
flutter build apk --release
```

Chemin de l'APK généré :

```text
build/app/outputs/flutter-apk/app-release.apk
```

Les fichiers de signature, mots de passe et clés secrètes ne sont pas inclus dans le dépôt GitHub.

La connexion au backend sur un appareil Android physique nécessite une configuration réseau adaptée et un serveur accessible, idéalement via HTTPS.
 État du projet

- [x] Développement frontend Flutter
- [x] Développement backend FastAPI
- [x] Gestion des contacts CRUD
- [x] Intégration SQLite
- [x] Gestion d'état avec Provider
- [x] Authentification JWT
- [x] Isolation des contacts par utilisateur
- [x] Internationalisation français/arabe
- [x] Validation des 30 tests automatisés
- [x] Configuration de la signature Android
- [x] Génération de l'APK Release
- [x] Versionnement et intégration GitHub
- [ ] Validation finale de la signature APK
- [ ] Test complet sur un appareil Android
- [ ] Publication sur Google Play Store
Aya Mechergui

Étudiante en informatique — ISGB

Projet académique Flutter — Année universitaire 2026-2027.

GitHub : https://github.com/eyamechergui-prog
