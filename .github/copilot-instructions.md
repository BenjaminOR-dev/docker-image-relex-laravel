# Copilot Instructions - Laravel Dev Image

This repository builds a Docker image for Laravel development.
All Copilot suggestions must respect this context.

## Repository Goal

- Development image (not production) for Laravel 12.
- Main stack:
	- Ubuntu 24.04
	- PHP 8.3 with Apache (mod_php)
	- Node.js 20 + npm
	- Composer
	- Xdebug configurable through environment variables
	- LDAP (`php-ldap`)
	- Supervisor + cron for Laravel scheduler

## Main Rule

Prioritize a simple, predictable development experience compatible with mounted volumes.
Avoid production-oriented hardening or tuning unless explicitly requested.

## Technical Conventions

- Laravel code is mounted at `/var/www`.
- Apache serves from `/var/www/public`.
- Keep dynamic UID/GID support via `WWWUSER` and `WWWGROUP`.
- Keep dynamic timezone support via `TZ`.
- Keep scheduler via cron running `php artisan schedule:run` every minute.
- Keep Supervisor as the process orchestrator inside the container.

## Expected Environment Variables

When Copilot proposes examples (`docker run`, `docker-compose`, docs), use these variables as baseline:

- `WWWUSER=1000`
- `WWWGROUP=1000`
- `TZ=America/Mexico_City`
- `XDEBUG_MODE=off` (daily work default)
- `XDEBUG_CLIENT_HOST=host.docker.internal`
- `XDEBUG_CLIENT_PORT=9003`

For active debugging, use:

- `XDEBUG_MODE=develop,debug`

## Docker Change Criteria

- Keep target versions: PHP 8.3 and Node.js 20.
- Avoid introducing unnecessary extra services or production-only tooling.
- Favor clear, cacheable build layers.
- Avoid breaking macOS/Linux compatibility for projects with mounted volumes.
- If packages or processes change, also update `README.md` and related config files.

## Key Files and Responsibilities

- `Dockerfile`: dependency installation and image build.
- `entrypoint.sh`: dynamic UID/GID, timezone, permissions, startup.
- `supervisord.conf`: main processes (Apache and cron).
- `cronfile`: Laravel scheduler every minute.
- `apache.conf`, `php.ini`, `xdebug.ini`: overrideable configuration.
- `README.md`: source of truth for usage, variables, and scope.

## Copilot Response Guidelines

- Respond in English, directly and actionably.
- When suggesting commands, provide examples ready to run.
- If a change impacts behavior, include a brief impact and validation note.
- If assumptions exist (for example, Laravel project path), state them explicitly.
- If a proposal goes beyond development scope, warn clearly.

## Out of Scope by Default

- Production security hardening.
- Production high-performance optimizations.
- Complex multi-stage architectures that make local debugging harder, unless explicitly requested.
