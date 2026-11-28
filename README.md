# Lina AI

AI-powered photo editing and poster creation app for web, iOS, Android, and desktop.

## Components

- `app/` — Flutter cross-platform UI
- `backend/` — FastAPI AI API
- `docker-compose.yml` — Local development services

## Quick start

### Backend

```bash
cd backend
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload
```

### Flutter app

```bash
cd app
flutter pub get
flutter run -d chrome
```

## Environment

Copy `backend/.env.example` to `backend/.env` and configure:

- `OPENAI_API_KEY`
- `SUPABASE_URL`
- `SUPABASE_KEY`

## MVP features

- Image upload
- AI edit prompt
- Background removal
- Poster text and templates
- Local preview and export
