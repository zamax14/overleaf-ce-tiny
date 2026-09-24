#!/bin/bash
set -e
PUID=${PUID:-1000}
PGID=${PGID:-1000}

# Overleaf corre sus servicios como www-data (uid 33). Hacerle chown de
# /var/lib/overleaf a otro uid le saca la escritura a los compiles y revienta
# con EACCES ("server error" al compilar). En vez de pelearle los permisos,
# a www-data le damos TU uid/gid: los archivos en ./data quedan a tu nombre
# en el host y la app sigue siendo dueña de lo suyo.
old_uid=$(id -u www-data)
old_gid=$(id -g www-data)
if [ "$old_uid" != "$PUID" ] || [ "$old_gid" != "$PGID" ]; then
  groupmod -o -g "$PGID" www-data
  usermod -o -u "$PUID" -g "$PGID" www-data
  # -o permite uid/gid duplicados: en esta imagen 1000 ya es "ubuntu".
  find / -xdev \( -uid "$old_uid" -o -gid "$old_gid" \) -exec chown -h "$PUID:$PGID" {} + 2>/dev/null || true
fi

chown -R "$PUID:$PGID" /var/lib/overleaf

exec "$@"
