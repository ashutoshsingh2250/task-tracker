#!/usr/bin/env bash
# Runs once, when the db volume is first created.
# tasktracker_owner owns the database and runs migrations. app_user owns nothing and is not a superuser,
# so RLS applies to it and it can never alter tables (PROJECT_SPEC.md Section 6.3). Its table privileges
# come only from the backend's migrations (app_user_privileges and later), never from default privileges.
# Mirrors the backend repo's scripts/provision-database.sql, plus CREATEDB and pg_signal_backend for local
# development and tests.
set -euo pipefail

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
  -v db="$TASKTRACKER_DB" \
  -v owner_password="$OWNER_DB_PASSWORD" \
  -v app_password="$APP_DB_PASSWORD" <<'SQL'
-- CREATEDB lets `prisma migrate dev` create its shadow database and the backend's integration tests create
-- a fresh database per run. Local development and CI only.
CREATE ROLE tasktracker_owner LOGIN CREATEDB PASSWORD :'owner_password';
CREATE ROLE app_user LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS PASSWORD :'app_password';
CREATE DATABASE :"db" OWNER tasktracker_owner;
-- The integration tests drop their database WITH (FORCE), which ends app_user's leftover connections.
-- Local development and CI only, like CREATEDB; production provisioning grants neither.
GRANT pg_signal_backend TO tasktracker_owner;
SQL

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$TASKTRACKER_DB" \
  -v db="$TASKTRACKER_DB" <<'SQL'
REVOKE ALL ON DATABASE :"db" FROM PUBLIC;
GRANT CONNECT, TEMPORARY ON DATABASE :"db" TO app_user;

ALTER SCHEMA public OWNER TO tasktracker_owner;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO app_user;
SQL
