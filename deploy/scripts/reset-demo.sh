#!/bin/sh
# Wipes the three demo databases and loads the fictional demo data again.
# Run by cron every night (see deploy/README.md), or by hand:
#   ./scripts/reset-demo.sh
# The bank recreates the same partner keys (deploy/.env), so the market and
# the taxi stay connected to it after the reset.
set -e
cd "$(dirname "$0")/.."

dc() { docker compose "$@"; }

echo "$(date) reset: bank"
dc exec -T bank-api sh -c 'php artisan migrate:fresh --force && php artisan db:seed --force'

echo "$(date) reset: market"
dc exec -T market-api sh -c 'php artisan migrate:fresh --force && php artisan db:seed --force'

echo "$(date) reset: maps"
dc exec -T maps-api sh -c 'php artisan migrate:fresh --force && php artisan teryaq:demo && php artisan teryaq:transit-demo'

# Workers hold ids from the old data (the moving demo buses): restart them.
dc restart maps-worker market-worker bank-worker

echo "$(date) reset: done"
