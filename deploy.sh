#!/usr/bin/env bash
# Deploy simple-api as a Docker container. Runs on the VPS.
#   deploy.sh          deploys the latest image
#   deploy.sh <tag>    deploys that image, e.g. a commit SHA (also used to roll back)

# Stop at the first command that fails, so a failed pull never removes the running app.
set -euo pipefail

IMAGE="ghcr.io/mussabat/simple-api"
NAME="simple-api"
HEALTH_URL="http://localhost:8000/health"
TAG="${1:-latest}"

echo "==> Pulling $IMAGE:$TAG"
docker pull --quiet "$IMAGE:$TAG"

echo "==> Replacing the container"
docker rm --force "$NAME" 2>/dev/null || true
docker run --detach --name "$NAME" --restart unless-stopped --publish 8000:8000 "$IMAGE:$TAG"

echo "==> Checking that the app responds"
if curl --silent --fail --output /dev/null --retry 10 --retry-delay 1 --retry-all-errors "$HEALTH_URL"; then
    echo "==> Done. Running $IMAGE:$TAG"
else
    echo "==> The app is not responding. Recent logs:" >&2
    docker logs --tail 30 "$NAME" >&2
    exit 1
fi
