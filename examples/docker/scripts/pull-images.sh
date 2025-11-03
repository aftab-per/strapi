#!/usr/bin/env bash
set -euo pipefail

echo "📥 Pulling base Docker images (this may take a few minutes)..."
echo ""
echo "Pulling node:20-bookworm-slim..."
docker pull node:20-bookworm-slim
echo "✓ node:20-bookworm-slim pulled"
echo ""
echo "Pulling mariadb:11..."
docker pull mariadb:11
echo "✓ mariadb:11 pulled"
echo ""
echo "Pulling postgres:16..."
docker pull postgres:16
echo "✓ postgres:16 pulled"
echo ""
echo "✅ All base images pulled successfully!"


