#!/usr/bin/env bash
set -euo pipefail

# Ensure seeder exists on host app (mounted into container)
if [ ! -f "app/strapi-v4-test/scripts/seed.js" ]; then
  mkdir -p "app/strapi-v4-test/scripts"
  cat > "app/strapi-v4-test/scripts/seed.js" <<"EOS"
"use strict";
const strapiFactory = require("@strapi/strapi");
(async () => {
  const app = await strapiFactory().load();
  await app.bootstrap();
  const runSeed = require("../database/seeds/test-data.js");
  await runSeed({ strapi: app });
  await app.destroy();
  process.exit(0);
})();
EOS
fi

# Run seeder in a one-off container to avoid conflicts with a running dev process
# Use exec instead of run to avoid spinning extra service containers
# Pass-through DB env to the exec'd process if provided
DB_ENV=()
[ -n "${DB_CLIENT:-}" ] && DB_ENV+=( -e DB_CLIENT="$DB_CLIENT" )
[ -n "${DATABASE_HOST:-}" ] && DB_ENV+=( -e DATABASE_HOST="$DATABASE_HOST" )
[ -n "${DATABASE_PORT:-}" ] && DB_ENV+=( -e DATABASE_PORT="$DATABASE_PORT" )

docker compose exec -T "${DB_ENV[@]}" strapi bash -lc '
  set -e
  cd /srv/app/strapi-v4-test
  node scripts/seed.js || true
'

echo "Seeding complete. If your dev server is running, you can restart it with: pnpm run restart (or restart:<db>)"
