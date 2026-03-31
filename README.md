# MedAssist TN

Ce dépôt contient:

- `Backend/`: API REST Spring Boot (Java 17)
- `Fr/`: application mobile Flutter

## Stack technique

### Backend

- Java 17
- Spring Boot 3.3.2
- Spring Web, Spring Security
- Spring Data JPA
- PostgreSQL
- JWT (jjwt)
- Mail (SMTP)
- Swagger UI (springdoc-openapi)

### Frontend (Flutter)

- Flutter (Dart SDK `^3.5.3`)
- `http`, `go_router`, `flutter_riverpod`
- `shared_preferences`
- `flutter_local_notifications`, `timezone`
- `flutter_tesseract_ocr`

## Structure du dépôt

- `Backend/`
  - `src/main/java/.../MedAssistBackendApplication.java`: point d’entrée Spring Boot
  - `src/main/resources/application.properties`: configuration (via variables d’environnement)
- `Fr/`
  - `lib/src/config/app_config.dart`: URL de base de l’API
  - `lib/src/data/remote`: appels HTTP
  - `lib/src/presentation`: écrans UI

## Prérequis

### Backend

- Java 17 (JDK)
- Maven (ou utiliser Maven via ton IDE)
- PostgreSQL (local ou distant)

### Front

- Flutter SDK installé et configuré (`flutter doctor`)
- Android Studio (ou autre) pour émulateur/SDK Android, ou Xcode pour iOS

## Configuration Backend (variables d’environnement)

Le fichier `Backend/src/main/resources/application.properties` est configuré pour lire les paramètres sensibles depuis des variables d’environnement.

### Base de données

- `SPRING_DATASOURCE_URL`
- `SPRING_DATASOURCE_USERNAME`
- `SPRING_DATASOURCE_PASSWORD`

Exemple (PowerShell Windows):

```powershell
$env:SPRING_DATASOURCE_URL="jdbc:postgresql://localhost:5432/medassist"
$env:SPRING_DATASOURCE_USERNAME="postgres"
$env:SPRING_DATASOURCE_PASSWORD="postgres"
```

### JWT

- `JWT_SECRET` (clé encodée base64 ou texte selon ton implémentation)
- `JWT_EXPIRATION_MS` (par défaut 86400000)

Exemple:

```powershell
$env:JWT_SECRET="change-me"
```

### SMTP (mail)

- `SPRING_MAIL_HOST` (par défaut `smtp.gmail.com`)
- `SPRING_MAIL_PORT` (par défaut `587`)
- `SPRING_MAIL_USERNAME`
- `SPRING_MAIL_PASSWORD`

Exemple:

```powershell
$env:SPRING_MAIL_USERNAME="your-email@gmail.com"
$env:SPRING_MAIL_PASSWORD="your-app-password"
```

Note: pour Gmail, utilise un **App Password** (pas ton mot de passe normal).

### Port

- `PORT` (par défaut `8080`)

## Lancer le Backend

Depuis `Backend/`:

```bash
mvn spring-boot:run
```

L’API sera disponible sur:

- `http://localhost:8080`

### Swagger

- Swagger UI: `http://localhost:8080/swagger-ui/index.html`
- OpenAPI JSON: `http://localhost:8080/v3/api-docs`

## Lancer l’application Flutter

Depuis `Fr/`:

```bash
flutter pub get
flutter run
```

## Configuration de l’URL API côté Flutter

L’URL par défaut est dans `Fr/lib/src/config/app_config.dart`.

Valeurs typiques:

- Android emulator: `http://10.0.2.2:8080`
- Web: `http://localhost:8080`
- Téléphone (même réseau que ton PC): `http://<IP_DE_TON_PC>:8080`

Override au run:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

## Endpoints d’auth (utilisés par l’app)

- `POST /api/auth/login`
  - body: `{ "email": "...", "password": "..." }`
  - response: `{ "token": "..." }`
- `POST /api/auth/register`
  - body: `{ "name": "...", "email": "...", "password": "..." }`
  - response: `{ "token": "..." }`

## Bonnes pratiques Git / Sécurité

- Ne commit/push **aucun secret** (mots de passe DB, SMTP, tokens).
- Utilise des variables d’environnement (déjà prévu dans `application.properties`).

## Troubleshooting

- Si la DB ne se connecte pas:
  - vérifier `SPRING_DATASOURCE_URL/USERNAME/PASSWORD`
  - vérifier que PostgreSQL tourne et que le port est accessible
- Si l’émulateur Android n’accède pas au backend local:
  - utiliser `http://10.0.2.2:8080` au lieu de `localhost`

