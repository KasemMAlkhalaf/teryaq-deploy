# Production image for the three Laravel backends (Teryaq Maps API, Market, Bank).
# Build context: the teryaq-platform folder. APP_DIR picks the backend.
# Served by FrankenPHP (Caddy + PHP) on port 80 inside the Docker network;
# the outer Caddy (deploy/Caddyfile) does HTTPS.
FROM dunglas/frankenphp:1-php8.4 AS base

RUN install-php-extensions pdo_pgsql zip intl opcache bcmath pcntl gd redis \
 && { \
      echo 'opcache.enable=1'; \
      echo 'opcache.enable_cli=1'; \
      echo 'opcache.validate_timestamps=0'; \
      echo 'opcache.memory_consumption=128'; \
      echo 'opcache.max_accelerated_files=20000'; \
      echo 'upload_max_filesize=10M'; \
      echo 'post_max_size=12M'; \
      echo 'expose_php=0'; \
    } > /usr/local/etc/php/conf.d/prod.ini \
 && cp /usr/local/etc/php/php.ini-production /usr/local/etc/php/php.ini

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

ARG APP_DIR
WORKDIR /app

# Dependencies first (cached while only code changes).
COPY ${APP_DIR}/composer.json ${APP_DIR}/composer.lock ./
RUN composer install --no-dev --no-interaction --no-scripts --no-autoloader --prefer-dist

COPY ${APP_DIR}/ ./
RUN rm -f .env \
 && composer dump-autoload --optimize --no-dev \
 && mkdir -p storage/framework/cache storage/framework/sessions storage/framework/views storage/logs bootstrap/cache \
 && chown -R www-data:www-data storage bootstrap/cache

COPY deploy/docker/laravel-entrypoint.sh /usr/local/bin/teryaq-entrypoint
RUN chmod +x /usr/local/bin/teryaq-entrypoint

# FrankenPHP serves /app/public on plain HTTP :80 (TLS is done in front).
ENV SERVER_NAME=":80" \
    APP_ENV=demo \
    APP_DEBUG=false \
    LOG_CHANNEL=stderr

EXPOSE 80
ENTRYPOINT ["teryaq-entrypoint"]
CMD ["frankenphp", "run", "--config", "/etc/frankenphp/Caddyfile"]
