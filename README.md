# APP-1 — Plateforme de Gestion des Demandes d'Internship

Plateforme web permettant aux candidats de soumettre des demandes de stage et aux administrateurs de les valider. L'accès aux candidatures est soumis à la complétion du profil utilisateur.

## Caractéristiques

- Inscription et authentification sécurisée via JWT
- Formulaire de profil multi-sections (informations personnelles, académiques, professionnelles)
- Vérification d'intégrité du profil avant soumission de demande
- Interface administrateur pour valider ou refuser les candidatures
- Stockage des données en base SQLite
- Interface responsive en Flutter Web

## Installation

### Prérequis

- Node.js (version 18 ou supérieure)
- Flutter SDK
- Un navigateur moderne (Chrome, Firefox, Safari)

### Backend

Depuis le dossier `backend` :

```bash
npm install
npm run seed
npm run dev
```

Le serveur démarre sur `http://localhost:3001`.

### Frontend

Depuis le dossier `flutter_app` (dans un autre terminal) :

```bash
flutter pub get
flutter run -d chrome
```

L'application s'ouvre automatiquement dans votre navigateur.

### Accès initial

Un compte administrateur est pré-configuré après l'exécution du seed :

- Email : `proprio@mail.com`
- Mot de passe : `jesuisleproprio`

## Architecture

### Backend (Express.js)

Les routes disponibles sont :

- `POST /auth/register` — créer un compte
- `POST /auth/login` — s'authentifier
- `GET /profile` — récupérer le profil
- `PUT /profile` — mettre à jour le profil
- `POST /applications` — soumettre une demande
- `GET /applications` — lister les demandes
- `PATCH /applications/:id/decision` — approuver ou refuser (administrateur uniquement)

### Frontend (Flutter Web)

L'interface comprend :

- **Page de connexion** : inscription et authentification
- **Tableau de bord** : menu principal
- **Profil** : formulaire pour saisir les informations personnelles et académiques
- **Demandes** : soumission et suivi des candidatures
- **Panneau administrateur** : validation et gestion des demandes

## Configuration

### Backend

Créer un fichier `.env` dans le dossier `backend` :

```
DATABASE_URL=file:./dev.db
JWT_SECRET=votre_secret_jwt_ici
PORT=3001
```

### Frontend

Créer un fichier `.env` dans le dossier `flutter_app` :

```
API_URL=http://localhost:3001
```

## Considérations de sécurité

Ce projet est fourni à titre de démonstration. Avant un déploiement en environnement de production, les points suivants doivent être adressés :

- Configurer un CORS restrictif (spécifier les origines autorisées uniquement)
- Mettre en place une limite de débit pour prévenir les attaques par force brute
- Ajouter une validation complète des données côté serveur
- Implémenter une expiration des tokens JWT
- Utiliser une solution de stockage sécurisée pour les tokens (HttpOnly cookies, etc.)
- Retirer ou sécuriser l'account administrateur par défaut
- Ajouter de la vérification d'email et un système de réinitialisation de mot de passe
- Implémenter le HTTPS
- Configurer les headers de sécurité HTTP (HSTS, Content-Security-Policy, etc.)
- Effectuer un audit des dépendances NPM et des packages Dart

## Dépendances

### Backend

- Express.js — framework web
- JWT (jsonwebtoken) — authentification
- bcryptjs — hachage de mots de passe
- SQLite3 — base de données
- CORS — gestion des requêtes cross-origin

### Frontend

- Flutter — framework UI
- Riverpod — gestion d'état
- Dio — client HTTP
- Flutter Secure Storage — stockage sécurisé

## Troubleshooting

### Le backend ne démarre pas (port déjà utilisé)

Si vous obtenez une erreur `EADDRINUSE`, le port 3001 est déjà occupé. Vous pouvez :

- Arrêter le processus utilisant le port
- Modifier la variable `PORT` dans le fichier `.env`

### Erreur CORS lors de l'accès depuis le frontend

Vérifiez que l'URL configurée dans `flutter_app/.env` correspond à celle du backend.

### JWT invalide

Vérifiez que la variable `JWT_SECRET` est identique entre les fichiers `.env` du backend et qu'elle n'a pas été modifiée après la génération du token.

## Structure du projet

```
APP-1/
├── backend/
│   ├── src/
│   │   ├── index.js       # Serveur Express et routes
│   │   └── db.js          # Couche d'accès à la base de données
│   ├── prisma/
│   │   └── seed.js        # Script de création des données initiales
│   ├── .env
│   └── package.json
├── flutter_app/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── services/      # Client API
│   │   ├── providers/     # Gestion d'état Riverpod
│   │   └── screens/       # Pages de l'application
│   ├── .env
│   └── pubspec.yaml
└── README.md
```

## Licence

Ce projet est à usage privé/interne.
