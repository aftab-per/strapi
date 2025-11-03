# Strapi v4 Docker Dev

Dead-simple Docker setup for testing Strapi migrations. Located in the Strapi monorepo at `examples/docker`. Defaults work without a `.env`. SQLite by default.

## Quick Start

```bash
pnpm run up              # Start with SQLite (default)
pnpm run up:postgres     # Start with Postgres
pnpm run up:mariadb      # Start with MariaDB
```

Open admin: `http://localhost:1337/admin`

- Admin credentials: `test@example.com` / `Testpassword1!`

## Commands

### Starting & Stopping

| Command                     | Description                                     |
| --------------------------- | ----------------------------------------------- |
| `pnpm run up`               | Start with SQLite (default database)            |
| `pnpm run up:sqlite`        | Start with SQLite database                      |
| `pnpm run up:postgres`      | Start with Postgres database                    |
| `pnpm run up:mariadb`       | Start with MariaDB database                     |
| `pnpm run restart`          | Restart Strapi container (SQLite)               |
| `pnpm run restart:sqlite`   | Restart Strapi container (SQLite)               |
| `pnpm run restart:postgres` | Restart Strapi container (Postgres)             |
| `pnpm run restart:mariadb`  | Restart Strapi container (MariaDB)              |
| `pnpm run down`             | Stop Strapi container and clean up              |
| `pnpm run stop`             | Stop all containers gracefully                  |
| `pnpm run kill`             | Force kill all containers (use if frozen)       |
| `pnpm run logs`             | View Strapi container logs (follow mode)        |
| `pnpm run pull-images`      | Pre-pull Docker images to see download progress |

### Seeding Data

| Command                  | Description                               |
| ------------------------ | ----------------------------------------- |
| `pnpm run seed`          | Seed data using default database (SQLite) |
| `pnpm run seed:sqlite`   | Seed data into SQLite database            |
| `pnpm run seed:postgres` | Seed data into Postgres database          |
| `pnpm run seed:mariadb`  | Seed data into MariaDB database           |

**Note:** Run seed commands while Strapi is running. They will populate the current database with test data.

### Snapshots (Database Backup)

Save snapshots with a name for easy restoration:

| Command                             | Description                                                            |
| ----------------------------------- | ---------------------------------------------------------------------- |
| `pnpm run snapshot:sqlite <name>`   | Save SQLite database snapshot (e.g., `pnpm run snapshot:sqlite empty`) |
| `pnpm run snapshot:postgres <name>` | Save Postgres database snapshot                                        |
| `pnpm run snapshot:mariadb <name>`  | Save MariaDB database snapshot                                         |
| `pnpm run snapshot:all <name>`      | Save all three databases at once                                       |
| `pnpm run snapshot:code <name>`     | Save code/app directory snapshot                                       |

If no name is provided, it defaults to current timestamp (e.g., `2025-01-15_14-30-45`).

### Restore Snapshots

Restore previously saved snapshots:

| Command                            | Description                                                     |
| ---------------------------------- | --------------------------------------------------------------- |
| `pnpm run restore:sqlite <name>`   | Restore SQLite database (e.g., `pnpm run restore:sqlite empty`) |
| `pnpm run restore:postgres <name>` | Restore Postgres database                                       |
| `pnpm run restore:mariadb <name>`  | Restore MariaDB database                                        |
| `pnpm run restore:code <name>`     | Restore code/app directory                                      |

**Important:** Restore operations will overwrite existing data!

### Wipe Data (Quick Reset)

Convenience commands to quickly restore to "empty" state:

| Command                  | Description                              |
| ------------------------ | ---------------------------------------- |
| `pnpm run wipe:sqlite`   | Restore SQLite to empty snapshot         |
| `pnpm run wipe:postgres` | Restore Postgres to empty snapshot       |
| `pnpm run wipe:mariadb`  | Restore MariaDB to empty snapshot        |
| `pnpm run wipe:all`      | Restore all databases to empty snapshots |

These are shortcuts for `pnpm run restore:* empty`.

### Legacy Commands

For timestamp-based snapshots (old method):

- `./scripts/snapshot.sh` - Create timestamp snapshot
- `./scripts/restore.sh snapshots/sqlite/<timestamp>.db` - Restore by path

## Configuration

- **Default database**: SQLite (stored in `app/strapi-v4-test/.tmp/data.db`)
- **Port**: `1337` (Strapi admin and API)
- **Host DB ports** (for external tools):
  - Postgres: `55432`
  - MariaDB: `33306`
- **No `.env` needed**: Defaults work out of the box
- **App location**: `app/strapi-v4-test/` (mounted into container)

Optional DB client packages (`pg` for Postgres, `mysql2` for MariaDB) will be installed automatically when needed.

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

## Future Improvements

### Project-Scoped Snapshots

**Planned Feature:** Support for multiple projects with different schemas using an "active project" concept.

When working with multiple Strapi projects (each with different content types and schemas), database snapshots need to be scoped to the specific project to ensure schema compatibility.

**Proposed workflow:**

```bash
# Set the active project
pnpm run project strapi-v4-test

# All snapshot/restore commands are now scoped to the active project
pnpm run snapshot:sqlite empty        # Saves to snapshots/strapi-v4-test/sqlite/empty.db
pnpm run restore:sqlite empty         # Restores from snapshots/strapi-v4-test/sqlite/empty.db
pnpm run snapshot:code base-state     # Saves to snapshots/strapi-v4-test/code/base-state.zip

# Switch to a different project
pnpm run project my-v5-app

# Commands now operate on my-v5-app snapshots
pnpm run snapshot:sqlite empty        # Saves to snapshots/my-v5-app/sqlite/empty.db
```

**Benefits:**

- Prevents accidental schema mismatches (e.g., restoring v4 snapshot to v5 project)
- Allows testing migrations between multiple projects
- Organizes snapshots by project automatically
- Ensures database snapshots always match the current project's schema

**Implementation:** This would require adding a project selection mechanism (storing active project in a config file or environment variable) and updating snapshot/restore scripts to prefix paths with the active project name.
