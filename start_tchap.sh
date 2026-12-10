#!/bin/bash

set -e

if command -v podman >/dev/null 2>&1 && podman info >/dev/null 2>&1; then
    COMPOSE_CMD="podman compose"; IS_PODMAN=1
elif command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    COMPOSE_CMD="docker compose"; IS_PODMAN=0
else
    echo "Error: neither a working podman nor a working docker daemon was found" >&2
    exit 1
fi
echo "Using runtime: $COMPOSE_CMD"

#remove all services
$COMPOSE_CMD --profile "*" down

if [ "$IS_PODMAN" = 1 ]; then
    # podman unshare chown -R 1000:1000 data/ secrets/ tmp/
    sudo chmod -R a+rwX secrets
    mkdir -p tmp/postgres data/postgres
    podman unshare chown -R 1000:1000 data/ secrets/        # services running as user 1000 (host 101000)
    podman unshare chown -R 999:999 data/postgres tmp/postgres   # postgres containers (host 100999)
    podman unshare chmod 700 data/postgres/data tmp/postgres 2>/dev/null || true   # PGDATA must be 0700/0750
fi

# chmod -R a+rwX data secrets tmp 2>/dev/null || true
cp tchap/synapse/homeserver.local.dev.light.yaml data-template/synapse/homeserver.yaml
cp tchap/mas/config.local.dev.yaml data-template/mas/config.yaml
cp tchap/tchap-web/config.local.json data-template/tchap-web/config.local.json

# pull latest version of images of tchap-web and mas-tchap
# $COMPOSE_CMD -f compose.yml -f compose-tchap-additional-services.yml pull tchap-web mas-tchap

# start docker compose with main services and tchap services
$COMPOSE_CMD -f compose.yml -f compose-tchap-additional-services.yml up -d