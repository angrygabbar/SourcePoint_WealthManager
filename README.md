# SourcePoint Wealth Manager

Wealth Manager is a separately versioned finance module for budgets, monthly cash flow, investments, loans, goals, reports, projections, and insights. SourcePoint remains the identity provider and website shell.

## Current integration boundary

- The React application is built and served by the `wealth-manager-frontend` container from this repository. SourcePoint's authenticated gateway proxies `/wealth-manager` and static assets to that service.
- SourcePoint issues a five-minute signed token after login. The Spring API validates that token and scopes every finance record to its linked Wealth Manager profile.
- The API and frontend are published as separate versioned GHCR images and deployed by this repository's production workflow. The operations workflow can start, stop, restart, or report status for the API, frontend, or both.
- The API continues using SourcePoint's PostgreSQL database because Wealth Manager profiles reference SourcePoint user IDs. The current production schema is Flyway V4. The production workflow backs up the full database and checks that the seven Wealth Manager table row counts stay unchanged during an API release.
- The frontend source, build, and runtime image are owned by this repository. The SourcePoint gateway remains responsible for login and issues short-lived tokens; it does not own the Wealth Manager UI bundle.

## Local development

Run the SourcePoint application and database from the SourcePoint repository, then start the Spring API:

```bash
cd backend
mvn spring-boot:run
```

Start the React development server in another terminal:

```bash
cd frontend
npm ci
npm run dev
```

The Vite server proxies the SourcePoint session-token endpoint and `/wealth-api` to SourcePoint on port 5000. Do not use development database credentials outside a local environment.

## Release workflow

1. Pull requests and pushes to `main` build the Spring API and React frontend, validate the deployment overlay, and build both container images. The CI workflow deliberately skips the existing test suite.
2. A push to `main` publishes the API and frontend separately as `ghcr.io/angrygabbar/sourcepoint-wealth-manager` and `ghcr.io/angrygabbar/sourcepoint-wealth-manager-frontend`, each with a commit-addressed `sha-*` tag for `linux/amd64` and `linux/arm64`.
3. A maintainer manually dispatches **Deploy Wealth Manager to production** with a published image tag. The job runs on the Mac mini runner labelled `wealth-manager-deploy` and uses the existing SourcePoint Compose project, database, and SSO configuration.
4. Before replacing the API container, deployment writes and validates a full PostgreSQL custom-format backup under `$HOME/.config/sourcepoint/backups/wealth-manager`, then requires successful Flyway V4 and captures finance-table row counts.
5. After the new API reports healthy, deployment checks those row counts again. It stops if the backup, schema precondition, health check, or row-count comparison fails.

Use the separate **Wealth Manager operations** workflow for a manual status, start, stop, or restart of the API, frontend, or both services.

The Actions `production` environment can be configured with required reviewers. The deployment workflow does not use SSH credentials or store database/SSO credentials in GitHub; it reads the existing server-side SourcePoint configuration.

## Existing data and migrations

Flyway migrations V1 through V4 describe the finance schema and SourcePoint account linkage. V4 is already applied to the current production database. New releases must not modify legacy rows without an explicit migration plan and a tested restore. The API uses `ddl-auto: validate`; Flyway owns schema changes.

If an older standalone Wealth Manager database contains financial data, that data is not copied into the SourcePoint database automatically. Export, map, import, and reconcile that database before retiring or redirecting any old installation. The deployment backup protects the current shared SourcePoint database; it does not replace an export from a different old database.

## Repository layout

- `backend/`: Spring Boot API, JWT validation, finance services, Flyway schema migrations, and API container.
- `frontend/`: React application and production build.
- `.github/workflows/`: CI, GHCR publishing, and manual production deployment.
- `scripts/`: database backup, schema precondition, and row-count verification used by deployment.

## Security and operations notes

- Keep the Spring API and frontend private on the SourcePoint Docker network. The deployment overlay exposes neither container through a public host port; SourcePoint keeps the login and routing boundary.
- The SourcePoint SSO secret must be the same for Flask token issuance and Spring JWT validation. Configure it in the server's protected `.env`; never commit it.
- Backups are stored on the Mac mini with owner-only permissions. Configure encrypted off-host copies and a restore exercise before using the service for higher-value financial records.
- The current module is a personal-finance tracker, not a bank, broker, tax adviser, or regulated portfolio system. It does not execute trades or move money.
