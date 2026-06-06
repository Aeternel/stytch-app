#!/usr/bin/env bash

set -euo pipefail

echo "Stopping existing containers..."
docker compose down --remove-orphans

echo "Building and starting services..."
docker compose up -d --build

echo "Running Django migrations..."
docker compose exec web python manage.py migrate

echo "Backend is up and migrated."