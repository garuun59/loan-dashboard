# Loan Dashboard — Easy Free Deployment

This version keeps the existing dashboard, login page, CSRF protection, sessions, admin/user management, and loan calculations, but replaces the local SQLite file with PostgreSQL.

## Why PostgreSQL?

Free Docker hosts generally use ephemeral container filesystems. A local SQLite database can therefore disappear when the container restarts or redeploys. This version stores the loan state, users, and sessions in a hosted PostgreSQL database instead.

A simple free setup is:

```text
Browser
   |
   v
Render Free Web Service (Docker)
   |
   v
Neon Free PostgreSQL
```

## 1. Create a free PostgreSQL database

Create a free project at Neon and copy its PostgreSQL connection string.

The connection string is used as `DATABASE_URL`.

## 2. Local Docker test

Copy `.env.example` to `.env` and set:

```env
DATABASE_URL=postgresql://USER:PASSWORD@HOST/DATABASE?sslmode=require
DATABASE_SSL=true
ADMIN_USERNAME=admin
ADMIN_PASSWORD=use-a-strong-password-here
```

Then run:

```bash
docker compose up -d --build
```

Open:

```text
http://localhost:3000
```

## 3. Deploy to Render

Push this directory to a GitHub repository.

In Render:

1. New -> Web Service
2. Connect the GitHub repository
3. Runtime: Docker
4. Instance type: Free
5. Health Check Path: `/health`
6. Add these environment variables:

```text
DATABASE_URL=<your Neon connection string>
DATABASE_SSL=true
ADMIN_USERNAME=admin
ADMIN_PASSWORD=<strong password>
NODE_ENV=production
SESSION_DAYS=8
```

Render will provide a public HTTPS URL similar to:

```text
https://loan-dashboard.onrender.com
```

## Existing loan data

The original SQLite database has been converted into `loan_state.json`. On the first startup of an empty PostgreSQL database, the application imports that loan state automatically.

It only seeds the state when `state.id=1` does not already exist, so later restarts and deployments do not overwrite your data.

## Security

- Passwords are hashed with Node.js `scrypt`.
- Sessions are stored server-side in PostgreSQL.
- Session cookies are HttpOnly and SameSite=Strict.
- CSRF protection is enabled for state-changing requests.
- User management is restricted to administrators.
- Accounts can be enabled/disabled.
- Password resets revoke existing sessions.
- The `/health` endpoint verifies database connectivity.
- HTTPS is provided by Render in production.

## Important free-host behavior

Render's free web service can spin down after inactivity, so the first request after an idle period may take around a minute. The PostgreSQL database is external to the container, so application restarts do not erase the loan data.

## Local development without Docker

Install Node.js 20+ and run:

```bash
npm install
npm start
```

Set `DATABASE_URL`, `DATABASE_SSL`, `ADMIN_USERNAME`, and `ADMIN_PASSWORD` first.
