#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Despliegue COMPLETO del Laboratorio 10 en Google Cloud.
# Se ejecuta en Google Cloud Shell (NO en tu PC).
#
# Uso:
#   bash deploy-gcp-cloudshell.sh <URL_REPO_API> <URL_REPO_WEB>
#
# Ejemplo:
#   bash deploy-gcp-cloudshell.sh https://github.com/tuusuario/libros-api.git \
#                                 https://github.com/tuusuario/libros-web.git
#
# Hace todo: crea lab-back y lab-front, abre puertos 3000 y 80, instala
# Node.js 22, clona los repos y despliega backend (PM2) y frontend (Nginx).
# ---------------------------------------------------------------------------
set -euo pipefail

API_REPO="${1:?Falta la URL del repo del backend}"
WEB_REPO="${2:?Falta la URL del repo del frontend}"
ZONE="us-central1-a"

echo "==> Creando VMs (si ya existen, se reutilizan)"
gcloud compute instances describe lab-back --zone="$ZONE" >/dev/null 2>&1 || \
  gcloud compute instances create lab-back --zone="$ZONE" --machine-type=e2-micro \
    --image-family=ubuntu-2204-lts --image-project=ubuntu-os-cloud --tags=lab-back
gcloud compute instances describe lab-front --zone="$ZONE" >/dev/null 2>&1 || \
  gcloud compute instances create lab-front --zone="$ZONE" --machine-type=e2-micro \
    --image-family=ubuntu-2204-lts --image-project=ubuntu-os-cloud --tags=lab-front

echo "==> Abriendo puertos (3000 backend / 80 frontend)"
gcloud compute firewall-rules describe allow-api-3000 >/dev/null 2>&1 || \
  gcloud compute firewall-rules create allow-api-3000 --allow=tcp:3000 --target-tags=lab-back
gcloud compute firewall-rules describe allow-web-80 >/dev/null 2>&1 || \
  gcloud compute firewall-rules create allow-web-80 --allow=tcp:80 --target-tags=lab-front

IP_BACK=$(gcloud compute instances describe lab-back --zone="$ZONE" \
  --format='get(networkInterfaces[0].accessConfigs[0].natIP)')
IP_FRONT=$(gcloud compute instances describe lab-front --zone="$ZONE" \
  --format='get(networkInterfaces[0].accessConfigs[0].natIP)')
echo "    IP_BACK  = $IP_BACK"
echo "    IP_FRONT = $IP_FRONT"

echo "==> Instalando Node.js 22 + git en ambas VMs (tarda ~2 min)"
for vm in lab-back lab-front; do
  gcloud compute ssh "$vm" --zone="$ZONE" --quiet --command \
    "curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash - && sudo apt-get install -y nodejs git"
done

echo "==> Desplegando BACKEND en lab-back"
gcloud compute ssh lab-back --zone="$ZONE" --quiet --command "
  rm -rf libros-api && git clone '$API_REPO' libros-api && \
  cd libros-api && chmod +x deploy-back.sh && ./deploy-back.sh '$IP_FRONT'"

echo "==> Desplegando FRONTEND en lab-front"
gcloud compute ssh lab-front --zone="$ZONE" --quiet --command "
  rm -rf libros-web && git clone '$WEB_REPO' libros-web && \
  cd libros-web && chmod +x deploy-front.sh && ./deploy-front.sh '$IP_BACK'"

echo
echo "=============================================="
echo " LISTO. Abre estas URLs en tu navegador:"
echo "   API health : http://$IP_BACK:3000/api/health"
echo "   Libros     : http://$IP_BACK:3000/api/libros"
echo "   Aplicación : http://$IP_FRONT"
echo "=============================================="
echo
echo "Anota las IPs para la entrega:"
echo "   IP_BACK  = $IP_BACK"
echo "   IP_FRONT = $IP_FRONT"
