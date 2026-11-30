# Wealth Manager module context

## Product and boundaries

Wealth Manager contains monthly finance, budgets, investments, loans, goals, reports, analytics, projections, and insights. The React frontend and Spring Boot API live in this repository. SourcePoint owns authentication, navigation, the short-lived SSO token, and the existing production PostgreSQL database.

The backend is independently containerized and released from this repository. The current React build remains served by the SourcePoint application so the existing `/wealth-manager` navigation and origin stay compatible. A future frontend cutover needs a SourcePoint gateway change before the frontend can be deployed independently.

## Request flow

```text
Browser at /wealth-manager
  -> SourcePoint serves the React build
  -> /api/v1/wealth-manager/token exchanges the current login for a five-minute JWT
  -> /wealth-api proxies requests to the independently released Spring API
  -> Spring validates issuer, audience, expiry, and SourcePoint user ID
  -> Spring reads/writes the profile-scoped tables in SourcePoint PostgreSQL
```

Finance rows reference a Wealth Manager profile UUID. That profile links to SourcePoint's `user.id` through `sourcepoint_user_id`. Existing profiles with a matching email are linked on first authenticated access; new users receive a profile on first access. Repositories scope finance operations to the linked profile.

## Data and migration invariants

- Flyway owns the Wealth Manager schema; Hibernate uses `ddl-auto: validate`.
- The current production database has applied Flyway V4.
- The existing API deployment must preserve `users`, `monthly_finance`, `monthly_budgets`, `goals`, `investments`, `loans`, and `reports` rows.
- The production deployment creates and validates a custom-format backup before replacing the API, verifies V4 is already successful, and compares those table counts before/after.
- An old standalone Wealth Manager database is a separate migration source. Its records are not imported by the shared-database schema migration. Export and reconcile that database before decommissioning it if it contains records that must be retained.

## Runtime and local development

- Spring runs on port 8080 with servlet context path `/api`.
- `/api/actuator/health` is the private deployment readiness endpoint; details are hidden.
- For local development, run SourcePoint on port 5000, run `mvn spring-boot:run` under `backend/`, and run `npm ci && npm run dev` under `frontend/`.
- Production DB credentials and `WEALTH_MANAGER_SSO_SECRET` remain on the Mac mini. They are not repository or GitHub Actions secrets.

## Delivery

- CI builds the API and frontend, validates the Compose overlay, and builds the API container. The current workflow does not run the Maven test suite.
- Main-branch image publication emits a SHA-tagged multi-platform GHCR API image.
- Manual deployment uses the dedicated `wealth-manager-deploy` self-hosted runner and changes only the `wealth-manager-api` service in the existing SourcePoint Compose project.
- The sourcepoint service remains responsible for the frontend and Flask proxy; this is the remaining deployment coupling for the UI.
