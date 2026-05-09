#!/bin/bash
if [ -z "$JARVIS_NOTIFY" ]; then
  echo "[notify-stop] ERROR: JARVIS_NOTIFY no está definida. Revisar ~/.zshrc" >&2
  exit 1
fi
source "$JARVIS_NOTIFY/config.env"

TEXT="✅ *Jarvis terminó*%0ASesión completada."
curl -s "${TELEGRAM_API}/sendMessage" -d "chat_id=${TELEGRAM_CHAT_ID}&text=${TEXT}&parse_mode=Markdown" > /dev/null
exit 0
