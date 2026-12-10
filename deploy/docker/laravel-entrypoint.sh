#!/bin/sh
# Runs before every Laravel container command.
# Only the web container (ROLE=web) migrates and loads the demo data;
# the queue/scheduler containers wait for it.
set -e
cd /app

php artisan package:discover --ansi >/dev/null

if [ "${ROLE:-web}" = "web" ]; then
  php artisan storage:link >/dev/null 2>&1 || true
  php artisan migrate --force

  # First start (no users yet): load the fictional demo data.
  HAS_USERS=$(php -r 'require "vendor/autoload.php"; $app = require "bootstrap/app.php"; $app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap(); echo Illuminate\Support\Facades\DB::table("users")->exists() ? "yes" : "no";')
  if [ "$HAS_USERS" = "no" ] && [ -n "$DEMO_SEED_CMD" ]; then
    echo "Empty database: loading the demo data ($DEMO_SEED_CMD)"
    sh -c "$DEMO_SEED_CMD" || echo "Demo data failed; see the log above"
  fi
else
  # Let the web container finish its migrations first.
  sleep "${WAIT_SECONDS:-30}"
fi

php artisan config:cache
php artisan route:cache
php artisan view:cache >/dev/null 2>&1 || true

exec "$@"
