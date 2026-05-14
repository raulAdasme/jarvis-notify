# CLAUDE.md

Entrypoint for Claude.

Resolve the Jarvis-OS root from the environment variable $JARVIS_OS.
Do not use relative paths or symlinks to locate the canonical root.

Pre-flight check:
If $JARVIS_OS is not defined or its target does not exist, reply exactly:
`Jarvis no operativo: revisa la variable de entorno JARVIS_OS en ~/.zshrc`
Do not proceed.

Load:
- $JARVIS_OS/policy.yaml
- $JARVIS_OS/context.md
- $JARVIS_OS/profile.md

profile.md describes the operator (working style, preferences, priorities). Use it to calibrate tone, depth and prioritization. It is not a task instruction file.

Run startup validation:
`$JARVIS_OS/tools/jarvis-check --startup $JARVIS_OS`

On startup validation:
- If success: reply exactly `Jarvis operativo`
- If failure: reply exactly `Jarvis no operativo: revisa <primer error reportado>`

Then follow Jarvis-OS policy and project-specific instructions.

## Browser Automation
Use agent-browser for visual testing. Core: 1. agent-browser open <url> 2. agent-browser snapshot -i 3. agent-browser screenshot --annotate 4. click/fill with @eN refs
