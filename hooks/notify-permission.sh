#!/bin/bash
INPUT=$(cat)
TOOL=$(echo "$INPUT" | jq -r '.tool_name // "tool"')
CMD=$(echo "$INPUT" | jq -r '.tool_input.command // .tool_input.file_path // ""' | head -c 100)

if [ -z "$JARVIS_NOTIFY" ]; then
  echo "[notify-permission] ERROR: JARVIS_NOTIFY no está definida. Revisar ~/.zshrc" >&2
  exit 1
fi
source "$JARVIS_NOTIFY/config.env"

TEXT="❓ *Permiso requerido*%0AHerramienta: ${TOOL}%0AComando: ${CMD}%0A%0AResponde en terminal: yes / no / always"
curl -s "${TELEGRAM_API}/sendMessage" -d "chat_id=${TELEGRAM_CHAT_ID}&text=${TEXT}&parse_mode=Markdown" > /dev/null
exit 0
