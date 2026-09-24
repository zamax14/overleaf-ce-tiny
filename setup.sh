#!/bin/bash
# Setup script to create .env and configure PUID/PGID

if [ ! -f .env ]; then
  echo "📄 Copiando .env.example a .env..."
  cp .env.example .env
fi

PUID=$(id -u)
PGID=$(id -g)

echo "🔧 Configurando permisos de archivos..."
echo "   PUID (tu UID): $PUID"
echo "   PGID (tu GID): $PGID"

# Update .env with actual PUID/PGID
sed -i "s/^PUID=.*/PUID=$PUID/" .env
sed -i "s/^PGID=.*/PGID=$PGID/" .env

echo "✅ .env actualizado con tu UID/GID"
echo ""
echo "🚀 Ahora puedes ejecutar:"
echo "   docker compose build"
echo "   docker compose up -d"

