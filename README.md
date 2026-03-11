# TaskCollab - Monorepo Fullstack Mobile

TaskCollab est une application SaaS B2B de gestion de taches collaborative:
- backend API REST Laravel 11 + PostgreSQL
- application mobile Expo React Native (TypeScript)
- architecture multi-organisation avec roles (`cto`, `lead_dev`, `developer`, `po`)

Ce README fusionne la documentation backend + mobile pour lancer et tester l'application complete depuis un seul depot.

## 1) Structure du projet

```text
.
|-- apps/
|   |-- backend/          # Laravel API + Docker + Makefile backend
|   `-- mobile/           # Expo React Native app
|-- .editorconfig
|-- .gitignore
|-- Makefile              # Commandes monorepo
`-- README.md
```

## 2) Stack technique

### Backend (`apps/backend`)
- Laravel 11
- PostgreSQL
- Laravel Sanctum (auth token)
- Policies + Form Requests + API Resources
- Docker Compose + Make

### Mobile (`apps/mobile`)
- Expo SDK 54
- React Native + TypeScript
- React Navigation
- Axios
- TanStack Query + Zustand
- AsyncStorage (session + cache local segmente)
- React Hook Form + Zod

## 3) Prerequis

- Docker Desktop demarre
- Make
- Node.js 20+
- npm

## 4) Configuration

### Backend
1. Copier le fichier d'environnement:
```bash
cd apps/backend
cp .env.example .env
```
2. Ajuster si besoin:
- `WEB_PORT` (API Laravel)
- `DB_FORWARD_PORT` (port PostgreSQL expose au host)
- `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`

### Mobile
Configurer l'URL API dans `apps/mobile/app.json`:
```json
{
  "expo": {
    "extra": {
      "apiBaseUrl": "http://VOTRE_IP_LAN:8001/api"
    }
  }
}
```

Alternative possible:
- `EXPO_PUBLIC_API_BASE_URL` (pris en charge aussi par `apps/mobile/src/constants/api.ts`)

## 5) Demarrage rapide (monorepo)

Depuis la racine du repo:

```bash
make backend-build
make backend-up
make backend-composer
make backend-keygen
make backend-fresh-seed
make backend-serve
```

API disponible sur:
- `http://localhost:8000/api` (ou selon `WEB_PORT`)

Dans un autre terminal:

```bash
make mobile-install
make mobile-start-clear
```

## 6) Commandes utiles

- Backend shell: `make backend-shell`
- DB shell: `make backend-db-shell`
- Backend logs: `make backend-logs`
- Backend tests: `make backend-test`
- Mobile typecheck: `make mobile-typecheck`
- Backend stop: `make backend-down`

## 7) Donnees de demo (seed)

Apres `make backend-fresh-seed`:

### Comptes
- CTO: `cto@technova.fr` / `password123`
- Lead Dev: `lead@technova.fr` / `password123`
- Developer: `dev@technova.fr` / `password123`
- PO: `po@technova.fr` / `password123`

### Codes d'invitation seedes
- `INVITE-LEAD-TECHNOVA` (target: `lead_dev`)
- `INVITE-DEV-TECHNOVA` (target: `developer`)

## 8) Flux d'inscription

- Premiere entreprise:
  - utiliser l'ecran mobile "Inscription CTO" (endpoint `POST /api/register-cto`)
- Ensuite:
  - le CTO genere des codes invitation pour `lead_dev` et `po`
  - les leads generent des codes invitation pour `developer`
  - l'inscription standard mobile utilise:
    - `invitation_code`
    - `email`
    - `password`
    - `password_confirmation`
    - endpoint `POST /api/register`

## 9) API (resume utile mobile)

### Contrat JSON uniforme
- succes: `{ "message": "...", "data": ..., "meta"?: ... }`
- erreur: `{ "message": "...", "errors"?: ... }`
- suppression tache: HTTP 200 + `{ "message": "...", "data": null }`

### Endpoints principaux
- Auth:
  - `POST /api/register-cto`
  - `POST /api/register`
  - `POST /api/login`
  - `POST /api/logout`
  - `GET /api/me`
- Metier:
  - `GET /api/users`
  - `GET/POST /api/tasks`
  - `GET/PUT/DELETE /api/tasks/{task}`
  - `PATCH /api/tasks/{task}/status`
  - `PATCH /api/tasks/{task}/confirm-blocked`
  - `GET /api/tasks/{task}/status-histories`
  - `GET/POST /api/tasks/{task}/comments`
  - `GET/POST /api/tasks/{task}/links`
  - `DELETE /api/task-links/{taskLink}`
  - `GET/POST /api/teams`
  - `GET/POST /api/teams/{team}/memberships`
  - `DELETE /api/teams/memberships/{teamMembership}`
  - `GET/POST /api/invitation-codes`
  - `PATCH /api/invitation-codes/{invitationCode}/revoke`
  - `GET/POST/PUT/DELETE /api/tags`

### Filtres de taches (`GET /api/tasks`)
- `scope=visible|created|assigned|unassigned`
- `status`, `priority`, `team_id`, `assignee_id`, `creator_id`
- `due_before`, `due_after` (inclusifs)
- `tag_ids[]` (OR)
- `search` (insensible a la casse, trim, `title` + `description`)
- pagination: `page`, `per_page` (defaut 15, max 50)

## 10) Regles metier importantes

- `cto`: lecture seule stricte (pas de mutation tache)
- `lead_dev`: creation/edition/suppression/assignation dans ses equipes gerees
- `developer`: uniquement ses taches assignees + transitions autorisees
- `po`: transitions limitees autour de `waiting_for_test`
- les transitions de statut passent uniquement par `PATCH /api/tasks/{task}/status`
- `PUT /api/tasks/{task}` rejette `status` (422)
- `blocked_reason` requis pour passer a `blocked`

## 11) DBeaver (PostgreSQL Docker)

Parametres de connexion:
- Host: `127.0.0.1`
- Port: valeur `DB_FORWARD_PORT` (defaut `5433`)
- Database: `DB_DATABASE`
- User: `DB_USERNAME`
- Password: `DB_PASSWORD`

## 12) Validation rapide

1. Ouvrir `http://localhost:8000/api` -> reponse JSON "TaskCollab API is running."
2. Lancer Expo puis se connecter avec un compte seede
3. Verifier navigation par role:
   - CTO: lecture seule
   - Lead: CRUD taches + assignation + tags + liens
   - Developer/PO: actions limitees au role
4. Verifier filtres et vue "En attente d'assignation"

## 13) Notes repository

- Projet unifie dans un seul depot Git racine.
- Backups des anciens depots dans:
  - `.git-backups/backend.git`
  - `.git-backups/mobile.git`
