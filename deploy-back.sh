#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Despliegue del backend libros-api en la VM lab-back (Ubuntu 22.04)
#
# Uso:
#   ./deploy-back.sh <IP_EXTERNA_FRONT>
# Ejemplo:
#   ./deploy-back.sh 34.123.45.67
#
# Compila el proyecto y lo deja corriendo con PM2 en el puerto 3000,
# permitiendo CORS únicamente desde http://<IP_EXTERNA_FRONT>.
# ---------------------------------------------------------------------------
set -euo pipefail

FRONT_IP="${1:-}"
if [ -z "$FRONT_IP" ]; then
  echo "Uso: $0 <IP_EXTERNA_FRONT>"
  echo "Ejemplo: $0 34.123.45.67"
  exit 1
fi

PORT="${PORT:-3000}"
CORS_ORIGIN="http://${FRONT_IP}"

echo "==> Instalando dependencias y compilando (npm ci && npm run build)"
npm ci
npm run build

echo "==> Verificando PM2"
if ! command -v pm2 >/dev/null 2>&1; then
  sudo npm install -g pm2
fi

echo "==> (Re)iniciando libros-api con PM2"
# Elimina una instancia previa para no dejar procesos duplicados.
pm2 delete libros-api >/dev/null 2>&1 || true
PORT="$PORT" CORS_ORIGIN="$CORS_ORIGIN" pm2 start dist/index.js --name libros-api --update-env

echo "==> Guardando estado de PM2 y arranque automático al reiniciar"
pm2 save
# pm2 startup imprime el comando systemd necesario; lo ejecutamos.
pm2 startup systemd -u "$USER" --hp "$HOME" | tail -n 1 | bash || true
pm2 save

echo
echo "Backend desplegado correctamente."
echo "  API local:      http://localhost:${PORT}/api/health"
echo "  API externa:    http://<IP_BACK>:${PORT}/api/health"
echo "  CORS permitido: ${CORS_ORIGIN}"
echo
echo "Comprueba con:  curl http://localhost:${PORT}/api/health"
