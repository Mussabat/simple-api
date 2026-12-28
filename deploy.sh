#!/usr/bin/env bash
# Deploy simple-api. Run this on the VPS:
#   ~/projects/simple-api/deploy.sh            deploys the latest main
#   ~/projects/simple-api/deploy.sh <commit>   deploys main up to that commit
#
# GitHub Actions passes the commit it tested, so newer untested code is never deployed.

# Stop at the first command that fails, so a failed pull never restarts the app.
set -euo pipefail

APP_DIR="$HOME/projects/simple-api"
SERVICE="simple-api"
HEALTH_URL="http://localhost:8000/health"
COMMIT="${1:-origin/main}"

echo "==> Going to $APP_DIR"
cd "$APP_DIR"

echo "==> Updating the code to $COMMIT"
git fetch origin main
git merge --ff-only "$COMMIT"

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
