#!/usr/bin/env node
const { execSync } = require('child_process');

const name =
  process.argv[2] || new Date().toISOString().slice(0, 19).replace(/[:-]/g, '-').replace('T', '_');
const dbClient = process.env.DB_CLIENT || 'sqlite';

const commands = {
  sqlite: `DB_CLIENT=sqlite ./scripts/named-snapshot.sh "${name}"`,
  postgres: `DB_CLIENT=postgres ./scripts/named-snapshot.sh "${name}"`,
  mysql: `DB_CLIENT=mysql ./scripts/named-snapshot.sh "${name}"`,
};

if (dbClient === 'all') {
  // Snapshot all three
  for (const [client, cmd] of Object.entries(commands)) {
    console.log(`Snapshoting ${client}...`);
    try {
      execSync(cmd, { stdio: 'inherit' });
    } catch (e) {
      console.error(`Warning: Failed to snapshot ${client}, continuing...`);
    }
  }
  console.log("All snapshots completed (some may have failed if containers weren't running)");
} else {
  execSync(commands[dbClient], { stdio: 'inherit' });
}
