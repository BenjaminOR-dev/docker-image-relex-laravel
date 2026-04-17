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

Los ejemplos de esta guía asumen que el servicio se llama `app`.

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

Abrir una shell Bash:

```bash
docker compose exec laravel bash
```

Abrir una shell como el usuario de desarrollo configurado dentro del contenedor:

```bash
docker compose exec -u devuser laravel bash
```

### Ejecutar Composer

Instalar dependencias PHP:

```bash
docker compose exec laravel composer install
```

Actualizar dependencias PHP:

```bash
docker compose exec laravel composer update
```

### Ejecutar npm

Instalar dependencias frontend:

```bash
docker compose exec laravel npm install
```

Levantar Vite en modo desarrollo:

```bash
docker compose exec laravel npm run dev
```

Generar assets de producción:

```bash
docker compose exec laravel npm run build
```

### Ejecutar Artisan

Comandos Artisan comunes:

```bash
docker compose exec laravel php artisan migrate
docker compose exec laravel php artisan db:seed
docker compose exec laravel php artisan optimize:clear
docker compose exec laravel php artisan queue:work
docker compose exec laravel php artisan tinker
```

### Instalar un proyecto Laravel nuevo

Si el directorio montado en `/var/www` está vacío, puedes crear un proyecto nuevo con:

```bash
docker compose exec laravel composer create-project laravel/laravel . "12.*"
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