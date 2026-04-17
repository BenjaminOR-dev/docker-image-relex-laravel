#!/usr/bin/env bash
set -e

USER_NAME=${USER_NAME:-devuser}
USER_GROUP=${USER_GROUP:-devgroup}
USER_ID=${WWWUSER:-1000}
GROUP_ID=${WWWGROUP:-1000}
TZ=${TZ:-UTC}
PHP_VERSION=${PHP_VERSION:-8.3}

# Validación
if [ "$SUPERVISOR_PHP_USER" != "root" ] && [ "$SUPERVISOR_PHP_USER" != "$USER_NAME" ]; then
  echo "SUPERVISOR_PHP_USER must be 'root' or '$USER_NAME'"
  exit 1
fi

# Ajustar GID
CURRENT_GID="$(id -g "$USER_NAME")"
if [ -n "$GROUP_ID" ] && [ "$CURRENT_GID" != "$GROUP_ID" ]; then
  if getent group "$GROUP_ID" >/dev/null 2>&1; then
    echo "GID $GROUP_ID already exists, skipping groupmod"
  else
    groupmod -g "$GROUP_ID" "$USER_GROUP"
  fi
fi

# Ajustar UID
CURRENT_UID="$(id -u "$USER_NAME")"
if [ -n "$USER_ID" ] && [ "$CURRENT_UID" != "$USER_ID" ]; then
  if getent passwd "$USER_ID" >/dev/null 2>&1; then
    echo "UID $USER_ID already exists, skipping usermod"
  else
    usermod -u "$USER_ID" "$USER_NAME"
  fi
fi

# Asegurar ownership del home
chown -R "$USER_NAME":"$USER_GROUP" "/home/$USER_NAME" || true

# Timezone dinámico para PHP
echo "date.timezone=${TZ}" > /etc/php/${PHP_VERSION}/cli/conf.d/99-timezone.ini
echo "date.timezone=${TZ}" > /etc/php/${PHP_VERSION}/apache2/conf.d/99-timezone.ini

# Composer cache
mkdir -p /.composer
chmod -R ugo+rw /.composer

# Permisos proyecto (puede ser pesado, pero necesario en bind mounts)
if [ -d "/var/www" ]; then
  chown -R "$USER_NAME":"$USER_GROUP" /var/www || true
fi

# Comando custom
if [ $# -gt 0 ]; then
  if [ "$SUPERVISOR_PHP_USER" = "root" ]; then
    exec "$@"
  else
    exec gosu "$USER_NAME" "$@"
  fi
fi

# Arranque normal
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf