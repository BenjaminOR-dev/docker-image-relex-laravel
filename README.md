# Relex Laravel 12 Dev Image (PHP 8.3 + Node 20)

Imagen Docker personalizada para RELEX con Laravel 12 para desarrollo local.

Incluye Apache, PHP 8.3, Node.js 20, Composer, Xdebug, soporte LDAP, scheduler de Laravel (cron) y configuración lista para usarse en proyectos reales.

---

## Características

- Ubuntu 24.04
- PHP 8.3
- Apache (mod_php)
- Node.js 20 + npm
- Composer
- Xdebug configurable
- Soporte LDAP (php-ldap)
- Supervisor (manejo de procesos)
- Cron integrado para schedule:run
- Timezone dinámico por variable de entorno
- UID/GID dinámico para evitar problemas de permisos

---

## Estructura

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

---

## Build

```bash
docker build -t benjaminordev/laravel:12-php8.3-node20-dev .
```

---

## Uso con docker-compose

```yaml
services:
  app:
    image: benjaminordev/laravel:12-php8.3-node20-dev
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

---

## Scheduler (Laravel)

El contenedor ya incluye cron configurado para ejecutar:

```bash
php artisan schedule:run
```

cada minuto.

---

## Xdebug

Variables:

```
XDEBUG_MODE=off
XDEBUG_CLIENT_HOST=host.docker.internal
XDEBUG_CLIENT_PORT=9003
```

Para activar debug:

```
XDEBUG_MODE=develop,debug
```

---

## Timezone

Se configura mediante:

```
TZ=America/Mexico_City
```

---

## Permisos (UID/GID)

```
WWWUSER=1000
WWWGROUP=1000
```

---

## Entrypoint

La imagen utiliza un entrypoint que:

- Ajusta UID/GID dinámicamente (WWWUSER / WWWGROUP)
- Configura el timezone de PHP automáticamente
- Corrige permisos en /var/www
- Permite ejecutar comandos personalizados
- Inicia supervisor (Apache + cron)

Esto evita problemas de permisos en entornos con volúmenes montados.

---

## Override de configuración

Los archivos de configuración pueden ser sobrescritos desde el proyecto usando volúmenes:

- apache.conf
- php.ini
- xdebug.ini
- supervisord.conf

Ejemplo:

```yaml
volumes:
  - ./docker/php.ini:/etc/php/8.3/apache2/conf.d/99-custom.ini
```

---

## Notas

- El proyecto Laravel debe montarse en `/var/www`
- Apache sirve desde `/var/www/public`
- Si no existe el proyecto, el contenedor sigue funcionando

---

## Uso previsto

Esta imagen está diseñada únicamente para desarrollo.

No incluye:

- hardening de seguridad
- optimizaciones de producción
- configuración de alto rendimiento

Para producción se recomienda usar imágenes específicas optimizadas.