# RELEX Laravel 12 Dev Image

Imagen Docker personalizada para RELEX, orientada a desarrollo local con Laravel 12.

Incluye Apache, PHP 8.3, Node.js 20, Composer, Xdebug, soporte LDAP, Supervisor y cron para el scheduler de Laravel.

## Características

- Ubuntu 24.04
- PHP 8.3
- Apache con mod_php
- Node.js 20 y npm
- Composer
- Xdebug configurable por variables de entorno
- Soporte LDAP con php-ldap
- Supervisor para manejo de procesos
- Cron integrado para ejecutar schedule:run
- Timezone dinámico mediante la variable TZ
- UID y GID dinámicos para evitar problemas de permisos con volúmenes montados

## Estructura del proyecto

```text
.
├── Dockerfile
├── entrypoint.sh
├── apache.conf
├── php.ini
├── xdebug.ini
├── supervisord.conf
├── cronfile
├── .dockerignore
└── README.md
```

## Build de la imagen

```bash
docker build -t benjaminordev/relex-laravel:12-dev .
```

## Uso con docker-compose

```yaml
services:
  laravel:
    image: benjaminordev/relex-laravel:12-dev
    ports:
      - "8000:80"
    volumes:
      - ./:/var/www
    environment:
      WWWUSER: 1000
      WWWGROUP: 1000
      TZ: America/Mexico_City
      XDEBUG_MODE: off
      XDEBUG_CLIENT_HOST: host.docker.internal
      XDEBUG_CLIENT_PORT: 9003
    extra_hosts:
      - "host.docker.internal:host-gateway"
```

Los ejemplos de esta guía asumen que el servicio se llama `laravel`.

## Comandos útiles

### Levantar la imagen

```bash
docker compose up -d --build
```

### Ver logs del contenedor

```bash
docker compose logs -f laravel
```

### Entrar al contenedor

Para tareas del proyecto sobre `/var/www`, usa `devuser`. El entrypoint ajusta su UID y GID con `WWWUSER` y `WWWGROUP`, lo que ayuda a evitar archivos creados como `root` en el volumen montado.

Flujo recomendado: abrir una shell Bash como usuario de desarrollo y ejecutar los comandos desde dentro del contenedor:

```bash
docker compose exec -u devuser laravel bash
```

Una vez dentro, puedes usar comandos más simples como estos:

```bash
composer install
npm install
php artisan migrate
php artisan optimize:clear
```

Si necesitas una shell como root para tareas administrativas del contenedor:

```bash
docker compose exec laravel bash
```

### Ejecutar Composer

Desde dentro del contenedor:

```bash
composer install
```

Actualizar dependencias PHP:

```bash
composer update
```

Si prefieres ejecutarlo sin entrar a la shell:

```bash
docker compose exec -u devuser laravel composer install
```

### Ejecutar npm

Desde dentro del contenedor:

```bash
npm install
```

Levantar Vite en modo desarrollo:

```bash
npm run dev
```

Generar assets de producción:

```bash
npm run build
```

Si prefieres ejecutarlo sin entrar a la shell:

```bash
docker compose exec -u devuser laravel npm install
```

### Ejecutar Artisan

Desde dentro del contenedor:

```bash
php artisan migrate
php artisan db:seed
php artisan optimize:clear
php artisan queue:work
php artisan tinker
```

Si prefieres ejecutarlo sin entrar a la shell:

```bash
docker compose exec -u devuser laravel php artisan migrate
```

### Instalar un proyecto Laravel nuevo

Si el directorio montado en `/var/www` está vacío, puedes crear un proyecto nuevo con:

```bash
composer create-project laravel/laravel . "12.*"
```

O directamente desde el host:

```bash
docker compose exec -u devuser laravel composer create-project laravel/laravel . "12.*"
```

### Ejecutar un comando puntual al arrancar el contenedor

La imagen permite ejecutar comandos personalizados en lugar de iniciar Supervisor. Por ejemplo:

```bash
docker run --rm -it \
  -e WWWUSER=1000 \
  -e WWWGROUP=1000 \
  -e TZ=America/Mexico_City \
  -v $(pwd):/var/www \
  benjaminordev/relex-laravel:12-dev \
  php artisan about
```

## Variables de entorno principales

| Variable | Valor recomendado | Descripción |
| --- | --- | --- |
| WWWUSER | 1000 | UID del usuario dentro del contenedor |
| WWWGROUP | 1000 | GID del grupo dentro del contenedor |
| TZ | America/Mexico_City | Timezone del sistema y PHP |
| XDEBUG_MODE | off | Desactiva Xdebug para trabajo diario |
| XDEBUG_CLIENT_HOST | host.docker.internal | Host del cliente de depuración |
| XDEBUG_CLIENT_PORT | 9003 | Puerto de Xdebug |

Para activar el modo de depuración:

```bash
XDEBUG_MODE=develop,debug
```

## Scheduler de Laravel

El contenedor ya incluye cron configurado para ejecutar este comando cada minuto:

```bash
php artisan schedule:run
```

## Timezone y permisos

La imagen soporta configuración dinámica mediante estas variables:

```bash
TZ=America/Mexico_City
WWWUSER=1000
WWWGROUP=1000
```

## Entrypoint

La imagen utiliza un entrypoint que:

- Ajusta UID y GID dinámicamente
- Configura el timezone de PHP automáticamente
- Corrige permisos en /var/www
- Permite ejecutar comandos personalizados
- Inicia Supervisor, Apache y cron

Esto ayuda a mantener una experiencia de desarrollo predecible con volúmenes montados.

## Override de configuración

Los archivos de configuración pueden sobrescribirse desde el proyecto usando volúmenes, por ejemplo:

- apache.conf
- php.ini
- xdebug.ini
- supervisord.conf

Ejemplo:

```yaml
volumes:
  - ./docker/php.ini:/etc/php/8.3/apache2/conf.d/99-custom.ini
```

## Notas

- El proyecto Laravel debe montarse en /var/www
- Apache sirve contenido desde /var/www/public
- Si el proyecto aún no existe, el contenedor puede iniciar igualmente

## Uso previsto

Esta imagen está diseñada únicamente para desarrollo. No incluye:

- hardening de seguridad para producción
- optimizaciones de alto rendimiento
- configuración específica para entornos productivos

Para producción se recomienda usar una imagen optimizada para ese propósito.