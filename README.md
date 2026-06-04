# STYTCH Backend

Scalable Django REST backend for the STYTCH fashion-social product.

## Stack

- Django + DRF
- JWT auth with SimpleJWT
- PostgreSQL-ready configuration
- Redis + Celery scaffolding
- Docker + Docker Compose
- Central API registration through `core/routing.py`

## Structure

- `config/`: project settings, URLs, ASGI/WSGI, Celery bootstrap
- `core/`: shared routing, pagination, permissions, base viewsets
- `apps/accounts`: auth, users, sessions, privacy, blocks
- `apps/closets`: closets, follows, rotations, daily stats
- `apps/stitches`: drops/stitches, likes, comments, shares, daily drop markers
- `apps/media_library`: upload intents and stitch media
- `apps/patches`: patches and stitch-patch relations
- `apps/racks`: racks and saved items
- `apps/feed`: feed endpoints
- `apps/events`: flexible events, entries, votes, badges
- `apps/notifications`: in-app notifications
- `apps/moderation`: reports and moderation cases
- `apps/analytics`: analytics event tracking

## Routing Convention

All API routes are registered in `core/routing.py`.

- Main URL entrypoint: `config/urls.py`
- No `urls.py` files are used inside domain apps
- Viewsets follow list/detail/write serializer separation

## Local Setup

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/python manage.py migrate
.venv/bin/python manage.py runserver
```

By default, `.env` uses SQLite for local development.

## Docker

```bash
docker compose up --build
```

Docker services force `DATABASE_ENGINE=postgres`, so the app uses the bundled Postgres and Redis containers.

## Notes

- Spotify/music provider integration is intentionally skipped for now, per request.
- Media upload flow is scaffolded around upload intents and direct-to-object-storage style URLs.
- Event scoring, notifications, and media processing are structured for Celery-based async expansion.
