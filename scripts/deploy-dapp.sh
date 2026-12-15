#!/bin/bash
set -euo pipefail

# Load environment variables (never commit .env.deploy)
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [ -f .env.deploy ]; then
    set -a
    # shellcheck disable=SC1091
    source .env.deploy
    set +a
else
    echo "Error: .env.deploy file not found"
    exit 1
fi

: "${FTP_USERNAME:?FTP_USERNAME required in .env.deploy}"
: "${FTP_PASSWORD:?FTP_PASSWORD required in .env.deploy}"
: "${FTP_HOST:?FTP_HOST required in .env.deploy}"
: "${FTP_REMOTE_DIR:?FTP_REMOTE_DIR required in .env.deploy}"

echo "Building dapp..."
cd "$ROOT/dapp"

yarn build

echo "Build complete. Uploading to cPanel..."

cd out
lftp -u "$FTP_USERNAME,$FTP_PASSWORD" "$FTP_HOST" <<EOF
set ssl:verify-certificate yes
mirror -R --delete --verbose . $FTP_REMOTE_DIR
bye
EOF

echo "Deployment successful!"
echo "Visit: https://dapp.fvcdigital.com"
