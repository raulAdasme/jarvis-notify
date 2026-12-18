#!/bin/bash
source "$(dirname "$0")/config.env"
TITLE="${1:-Jarvis}"
MESSAGE="${2:-Sin mensaje}"
TEXT="🤖 *${TITLE}*%0A${MESSAGE}"
if curl -sf "${TELEGRAM_API}/sendMessage" \
  -d "chat_id=${TELEGRAM_CHAT_ID}&text=${TEXT}&parse_mode=Markdown" \
  > /dev/null; then
  echo "[notify] ✓ Enviado: ${TITLE}"
else
  echo "[notify] ✗ No se pudo enviar: ${TITLE}" >&2
fi
mkdir -p "$(dirname "$LOG_FILE")"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] ${TITLE} | ${MESSAGE}" >> "$LOG_FILE"
