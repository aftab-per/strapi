# Strapi v4 Docker Dev

Dead-simple Docker setup for testing Strapi migrations. Located in the Strapi monorepo at `examples/docker`. Defaults work without a `.env`. SQLite by default.

## Start

- SQLite (default): `pnpm run up` or `pnpm run up:sqlite`
- Postgres: `pnpm run up:postgres`
- MariaDB: `pnpm run up:mariadb`
- Restart Strapi (only): `pnpm run restart` (or `restart:sqlite`/`restart:postgres`/`restart:mariadb`)
- Seed data: `pnpm run seed` (run while Strapi is up, seeds current DB)
- Logs: `pnpm run logs`
- Stop: `pnpm run down`

Open admin: `http://localhost:1337/admin`

- Admin credentials: `test@example.com` / `Testpassword1!`

Notes:

- No `.env` needed for defaults. The app binds to `0.0.0.0:1337`.
- Host DB ports (for external tools): Postgres `55432`, MariaDB `33306`.
- This setup starts as Strapi v4. To upgrade to v5 using workspace packages, see [Upgrading to v5](#upgrading-to-v5) below.

## Snapshots

**Named snapshots (recommended):**

- Save: `pnpm run snapshot:sqlite <name>` (e.g., `pnpm run snapshot:sqlite empty`)
- Save: `pnpm run snapshot:postgres <name>`
- Save: `pnpm run snapshot:mariadb <name>`
- Save all DBs: `pnpm run snapshot:all <name>` (snapshots all 3 DBs)
- Save code: `pnpm run snapshot:code <name>`
- Restore: `pnpm run restore:sqlite <name>` (e.g., `pnpm run restore:sqlite empty`)
- Restore: `pnpm run restore:postgres <name>`
- Restore: `pnpm run restore:mariadb <name>`
- Restore code: `pnpm run restore:code <name>`

## Wipe data (restore named 'empty' snapshots)

- SQLite: `pnpm run wipe:sqlite`
- Postgres: `pnpm run wipe:postgres`
- MariaDB: `pnpm run wipe:mariadb`
- All: `pnpm run wipe:all`

If no name is provided for snapshot, it defaults to current timestamp.

**Legacy timestamp snapshots:**

- Create: `./scripts/snapshot.sh`
- Restore: `./scripts/restore.sh snapshots/sqlite/<timestamp>.db`

Optional DB client packages will be installed automatically by the `up:*` scripts when needed (`pg` for Postgres, `mysql2` for MariaDB).

## Upgrading to v5

To upgrade this setup to use Strapi v5 from the local monorepo workspace:

1. Edit `app/strapi-v4-test/package.json`
2. Replace Strapi dependencies with `workspace:*` references, for example:
   ```json
   {
     "dependencies": {
       "@strapi/plugin-cloud": "workspace:*",
       "@strapi/plugin-i18n": "workspace:*",
       "@strapi/plugin-users-permissions": "workspace:*",
       "@strapi/strapi": "workspace:*"
     }
   }
   ```
3. Make sure the monorepo is built: `yarn build` (from monorepo root)
4. From this directory, run: `yarn install` (to link workspace packages)
5. Docker containers will install their own copies of packages when they run

Note: The original v4 setup is preserved so you can always restore to test migrations from a clean v4 state.
