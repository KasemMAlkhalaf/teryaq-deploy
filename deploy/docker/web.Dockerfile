# The front door: Caddy (HTTPS for every subdomain, reverse proxy) plus the
# static sites: the portfolio landing page and the web builds of the three
# Flutter apps. Build context: the teryaq-platform folder.
FROM debian:bookworm-slim AS flutter
# The same Flutter as development (flutter --version), from the official repo.
ARG FLUTTER_VERSION=3.47.8
RUN apt-get update \
 && apt-get install -y --no-install-recommends git curl unzip xz-utils ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && git clone --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git /flutter \
 && git config --global --add safe.directory /flutter
ENV PATH="/flutter/bin:${PATH}" FLUTTER_SUPPRESS_ANALYTICS=true
RUN flutter config --no-analytics --enable-web && flutter precache --web

ARG DOMAIN
# Optional: sharp MapTiler street map in Teryaq Maps (empty = OpenStreetMap tiles).
ARG MAPTILER_KEY=
WORKDIR /src

COPY teryaq_app/pubspec.yaml teryaq_app/pubspec.lock maps/
COPY teryaq-bank/apps/mobile/pubspec.yaml teryaq-bank/apps/mobile/pubspec.lock bank/
COPY teryaq-market/apps/mobile/pubspec.yaml teryaq-market/apps/mobile/pubspec.lock market/
RUN cd maps && flutter pub get && cd ../bank && flutter pub get && cd ../market && flutter pub get

COPY teryaq_app/ maps/
COPY teryaq-bank/apps/mobile/ bank/
COPY teryaq-market/apps/mobile/ market/

# Each app talks to its public API address.
RUN cd maps && flutter build web --release --dart-define=API_URL=https://maps-api.${DOMAIN} --dart-define=MAPTILER_KEY=${MAPTILER_KEY} --output /out/maps
RUN cd bank && flutter build web --release --dart-define=API_URL=https://bank-api.${DOMAIN}/api/v1 --dart-define=DEMO=true --output /out/bank
RUN cd market && flutter build web --release --dart-define=API_URL=https://market-api.${DOMAIN}/api/v1 --dart-define=WEB_URL=https://market.${DOMAIN} --output /out/market
# A build that "succeeds" without its fonts shows no icons: fail loudly instead.
RUN for app in maps bank market; do test -s /out/$app/assets/fonts/MaterialIcons-Regular.otf || { echo "$app: icon font missing"; exit 1; }; done

FROM caddy:2
COPY --from=flutter /out /srv
COPY deploy/landing /srv/landing
COPY deploy/portfolio /srv/portfolio
COPY brand/mark.png brand/mark_white.png /srv/landing/
COPY deploy/Caddyfile /etc/caddy/Caddyfile
