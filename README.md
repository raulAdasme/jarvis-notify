# jarvis-notify

Sistema de notificaciones a Telegram para los agentes Jarvis (Claude Code).

## Qué hace

Envía notificaciones push a Telegram en tres momentos del ciclo de vida de una sesión de Claude Code:

- **Inicio de sesión** — cuando el agente arranca
- **Fin de sesión** — cuando el agente termina (`Stop` hook)
- **Permission requests** — cuando Claude Code solicita autorización para ejecutar una herramienta (`PreToolUse` hook)

Las notificaciones son **unidireccionales** hoy: el usuario recibe el mensaje en Telegram pero debe volver al Mac para responder. La bidireccionalidad (responder desde Telegram con botones tap) está planificada para **Spinel-02** — ver [`docs/bidireccional-design.md`](docs/bidireccional-design.md).

## Requisitos

- macOS o Linux con `bash` y `curl`
- Bot de Telegram creado vía [@BotFather](https://t.me/BotFather)
- Las siguientes variables de entorno definidas en `~/.zshrc`:

```bash
export JARVIS_NOTIFY="$HOME/Developer/ai-tools/jarvis-notify"
export JARVIS_TELEGRAM_TOKEN="<tu-token>"
export JARVIS_TELEGRAM_CHAT_ID="<tu-chat-id>"
```

## Setup

1. Clonar el repo:
   ```bash
   git clone https://github.com/raulAdasme/jarvis-notify.git ~/Developer/ai-tools/jarvis-notify
   ```

2. Configurar variables de entorno en `~/.zshrc` (ver Requisitos arriba) y recargar:
   ```bash
   source ~/.zshrc
   ```

3. Copiar config de entorno:
   ```bash
   cp config.env.example config.env
   ```
   `config.env` toma los tokens del environment automáticamente — no editar esas líneas.

4. Registrar los hooks en Claude Code (`~/.claude/settings.json`):
   ```json
   {
     "hooks": {
       "PreToolUse": [
         { "command": "bash $JARVIS_NOTIFY/hooks/notify-permission.sh" }
       ],
       "Stop": [
         { "command": "bash $JARVIS_NOTIFY/hooks/notify-stop.sh" }
       ]
     }
   }
   ```

5. Probar:
   ```bash
   bash notify.sh "Test" "jarvis-notify operativo"
   ```

## Archivos

| Archivo | Descripción |
|---|---|
| `notify.sh` | Script base: envía mensaje a Telegram y registra en log |
| `config.env` | Variables de entorno runtime (gitignored, no versionar) |
| `config.env.example` | Template documentado para generar `config.env` |
| `hooks/notify-permission.sh` | Hook `PreToolUse`: notifica permission requests |
| `hooks/notify-stop.sh` | Hook `Stop`: notifica fin de sesión |
| `docs/bidireccional-design.md` | Diseño de bidireccionalidad para Spinel-02 |

## Arquitectura

- **Single source of truth para tokens**: `~/.zshrc` — `config.env` los lee del environment, nunca los almacena directamente.
- **Paths via `$JARVIS_NOTIFY`**: ningún script usa rutas absolutas hardcodeadas; todos los scripts son portables entre máquinas.
- **Hooks stateless**: cada hook es un script bash independiente que carga `config.env` y hace una llamada curl.

## Roadmap

- **Spinel-01** *(actual)* — Repo limpio, versionado, tokens en environment, paths portables.
- **Spinel-02** — Bidireccionalidad: responder permission requests desde Telegram con botones inline. Diseño en [`docs/bidireccional-design.md`](docs/bidireccional-design.md).

## Lineage

Migrado a Spinel-01 el 2026-05-08. Código previo (`jarvis.sh`, `jarvis-ask.sh`, `jarvis-claude.py`) eliminado por estar sin uso o roto; puede recuperarse del historial pre-Spinel-01 si se necesita. Symlinks absolutos a jarvis-os eliminados — jarvis-notify es un repo de servicios independiente.
