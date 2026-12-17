#!/bin/sh
# Makes deploy/.env with fresh random secrets, and the storage key file.
# Run once on the server:  ./scripts/init-env.sh example.com you@example.com
# It refuses to overwrite an existing .env (that would cut every login and
# break the links between the projects).
set -e
cd "$(dirname "$0")/.."

DOMAIN="$1"
EMAIL="$2"
if [ -z "$DOMAIN" ] || [ -z "$EMAIL" ]; then
  echo "Usage: $0 <domain> <email for the HTTPS certificates>" >&2
  exit 1
fi
if [ -f .env ]; then
  echo ".env already exists. Delete it yourself first if you really want new secrets." >&2
  exit 1
fi

rand() { openssl rand -hex "$1"; }
appkey() { echo "base64:$(openssl rand -base64 32)"; }

S3_KEY="teryaq$(rand 6)"
S3_SECRET="$(rand 24)"

umask 077
cat > .env <<EOF
# Teryaq public demo settings. Secret: never commit or share this file.
DOMAIN=$DOMAIN
ACME_EMAIL=$EMAIL

MAPS_APP_KEY=$(appkey)
MAPS_DB_PASSWORD=$(rand 20)

MARKET_APP_KEY=$(appkey)
MARKET_DB_PASSWORD=$(rand 20)
MEILI_MASTER_KEY=$(rand 24)
MARKET_S3_KEY=$S3_KEY
MARKET_S3_SECRET=$S3_SECRET

BANK_APP_KEY=$(appkey)
BANK_DB_PASSWORD=$(rand 20)
CARD_ISSUER_WEBHOOK_SECRET=$(rand 24)

# Server keys the bank gives the market and the taxi ("key_id.secret"),
# and the secrets the bank signs their payment notifications with.
MARKET_BANK_KEY=tbk_$(rand 8).$(rand 20)
MARKET_BANK_WEBHOOK_SECRET=whsec_$(rand 16)
TAXI_BANK_KEY=tbk_$(rand 8).$(rand 20)
TAXI_BANK_WEBHOOK_SECRET=whsec_$(rand 16)
KASHO_BANK_KEY=tbk_$(rand 8).$(rand 20)
KASHO_BANK_WEBHOOK_SECRET=whsec_$(rand 16)
GYM_BANK_KEY=tbk_$(rand 8).$(rand 20)
GYM_BANK_WEBHOOK_SECRET=whsec_$(rand 16)
EOF

cat > seaweedfs-s3.json <<EOF
{
  "identities": [
    {
      "name": "teryaq-market-api",
      "credentials": [{ "accessKey": "$S3_KEY", "secretKey": "$S3_SECRET" }],
      "actions": ["Admin", "Read", "List", "Tagging", "Write"]
    },
    { "name": "anonymous", "actions": ["Read:market-public"] }
  ]
}
EOF
chmod 644 seaweedfs-s3.json

echo "Done: deploy/.env and deploy/seaweedfs-s3.json for $DOMAIN"
