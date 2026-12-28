#!/usr/bin/env bash
# Deploy the latest version of simple-api. Run this on the VPS:
#   ~/projects/simple-api/deploy.sh

# Stop at the first command that fails, so a failed pull never restarts the app.
set -euo pipefail

APP_DIR="$HOME/projects/simple-api"
SERVICE="simple-api"
HEALTH_URL="http://localhost:8000/health"

echo "==> Going to $APP_DIR"
cd "$APP_DIR"

echo "==> Pulling the latest code from GitHub"
git pull --ff-only origin main

echo "==> Installing dependencies"
.venv/bin/pip install --quiet -r requirements.txt

echo "==> Restarting $SERVICE"
sudo systemctl restart "$SERVICE"

echo "==> Checking that the app responds"
if curl --silent --fail --output /dev/null --retry 10 --retry-delay 1 --retry-connrefused "$HEALTH_URL"; then
    echo "==> Done. Running commit: $(git log -1 --oneline)"
else
    echo "==> The app is not responding. Recent logs:" >&2
    sudo journalctl -u "$SERVICE" -n 30 --no-pager >&2
    exit 1
fi
