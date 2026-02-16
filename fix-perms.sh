#!/bin/bash
PUID=${PUID:-1000}
PGID=${PGID:-1000}

# Create user/group if they don't exist
if ! getent group $PGID > /dev/null; then
  groupadd -g $PGID sharelatex
fi

if ! getent passwd $PUID > /dev/null; then
  useradd -u $PUID -g $PGID -o -d /var/lib/overleaf -s /usr/sbin/nologin sharelatex || true
fi

# Fix ownership of data directories
if [ -d /var/lib/overleaf ]; then
  chown -R $PUID:$PGID /var/lib/overleaf
fi

# Run the original entrypoint
exec "$@"
