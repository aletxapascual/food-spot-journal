# Food Spot Journal

Final project for Mobile Device Programming (Flutter) by Aletxa Pascual Macías, Mateo Aguilar and Manuel Fajardo.

A journal for local food spots that don't appear on Google Maps: street stalls, market stands and small family restaurants. Each spot stores a photo of the dish, a voice-dictated review, the exact GPS location and its visits (date, price paid, would return). Everything is saved on the phone first, and spots are shared with the community through a FastAPI web service backed by PostgreSQL.

## Features

| Requirement | Implementation |
|---|---|
| Scaffold, AppBar, Drawer, navigation, Hero | 8 named routes, Drawer in its own widget, Hero animation of the dish photo from list to detail |
| Images and scrolling widgets | Dish photos, `ListView` for the list, detail and log, `GridView` for Community |
| Data passed between screens | Spots travel as route `arguments`; forms return a result with `Navigator.pop` |
| Forms | Text (name, review), numeric (price), boolean (`Switch`), date picker (`showDatePicker`) and category dropdown |
| Gadgets | Camera and gallery (`image_picker`), microphone (`speech_to_text`), GPS (`geolocator`), fingerprint (`local_auth`) |
| On-device storage | SQLite with 3 entities the user writes to (`categories` with user-created categories, `food_spots`, `visits`) and the flat file `activity_log.txt` |
| Web service | FastAPI + SQLAlchemy + PostgreSQL: register spots and visits, list shared spots |
| Map | `flutter_map` + OpenStreetMap in the detail views |

If a permission is denied or the server is not running, the app shows a message and keeps working: the spot is always saved on the phone first.

## Project structure

```
lib/                                Flutter app
├── main.dart                       App root and named routes
├── models/                         FoodSpot, Visit, Category, RemoteSpot (toMap / fromMap / toJson)
├── data/
│   ├── database_helper.dart        Singleton SQLite connection: 3 tables, version 2 migration
│   └── activity_log.dart           Flat file activity_log.txt
├── services/                       Camera, speech, location, biometric and API (http) services
├── screens/                        Lock, Home, AddSpot, Detail, AddVisit, Community, CommunityDetail, ActivityLog
└── widgets/                        Drawer, card, image, map and the shared visit form fields

backend/                            Web service (FastAPI)
├── database.py                     Engine and session (DATABASE_URL from .env)
├── models.py                       ORM entities
├── schemas.py                      Pydantic v2 DTOs
├── repository.py                   Queries with joinedload
├── service.py                      Business rules
├── router.py                       REST routes under /api/v1
├── main.py                         Entry point (Uvicorn)
└── database/schema.sql             PostgreSQL script: tables and categories
```

## API

| Method | Route | Description |
|---|---|---|
| GET | `/api/v1/categories` | List categories |
| GET | `/api/v1/spots` | List shared spots with category and visits |
| GET | `/api/v1/spots/{id}` | One spot (404 if missing) |
| POST | `/api/v1/spots` | Register a spot with its first visit; the category is matched by name or created |
| POST | `/api/v1/spots/{id}/visits` | Register a visit for an existing spot |

Invalid data returns 422, missing spots 404, and if the database is down every route returns 503.

## Tests

```bash
cd backend
.venv\Scripts\pip install -r requirements-dev.txt
.venv\Scripts\python -m pytest
```

```bash
flutter test
```

The API tests (11) use a temporary in-memory database, never the real PostgreSQL. The app tests (7) cover the models' SQLite and JSON conversions.

## Running

### 1. Database (PostgreSQL)

With Docker (replace `YOUR_PASSWORD`):

```bash
docker run -d --name food-spot-db -e POSTGRES_USER=food_spot -e POSTGRES_PASSWORD=YOUR_PASSWORD -e POSTGRES_DB=food_spot_journal -p 5435:5432 -v ./backend/database/schema.sql:/docker-entrypoint-initdb.d/01_schema.sql postgres:16
```

Or create the database `food_spot_journal` in any PostgreSQL and run `backend/database/schema.sql`.

### 2. Web service

```bash
cd backend
python -m venv .venv
.venv\Scripts\pip install -r requirements.txt
copy .env.example .env
.venv\Scripts\python -m uvicorn main:app --host 127.0.0.1 --port 8000
```

Write your database URL in `backend/.env` (it is not committed). Interactive docs: http://127.0.0.1:8000/docs

### 3. App

```bash
flutter pub get
flutter run
```

The emulator reaches the web service at `http://10.0.2.2:8000`. On the Android emulator:

- **Location**: Extended controls > Location > set a point on the map.
- **Microphone**: Extended controls > Microphone > enable "Enable Host Microphone Access". Use an emulator image with Google Play.
- **Fingerprint**: in Android Settings > Security, set a PIN and add a fingerprint; use Extended controls > Fingerprint > Touch sensor.
- **Camera**: the emulator camera shows a virtual scene that can be photographed.
