# Bidirectional Notifications — Design Document

**Status:** Design only. Not implemented in Spinel-01.

---

## Goal

Allow the user to respond to Claude Code permission requests directly from Telegram using tappable inline buttons (yes / yes always / no), and have those responses route back to the terminal session that issued the request.

Today, notifications are unidirectional: the user receives a Telegram message but must return to the Mac to answer. Spinel-02 closes this loop so the user never needs to leave their phone for routine permission grants.

---

## Open Design Questions

### Q1 — Webhook vs Polling

Telegram supports two update modes:

- **Webhook**: Telegram pushes updates to a public HTTPS endpoint. Requires a server or tunnel (ngrok, Cloudflare Tunnel) to be always reachable. More complex for a personal local system.
- **Polling**: A local process calls `getUpdates` on a loop. No public endpoint needed. Simple, self-contained, runs entirely on the Mac.

**Decision pending.** Probable: polling. Simpler to operate, no external dependency, acceptable latency for personal use.

---

### Q2 — Session Identification

When a permission request is sent, how does the response find its way back to the correct terminal session?

Options considered:

- **UUID per session** embedded in the Telegram message and buttons. Response carries the UUID; poller routes it to the correct session file. Clean, scales to parallel sessions.
- **Global last-response file** (`~/.jarvis/last-response`). Fragile under parallel sessions — second response overwrites the first.
- **FIFO or temp file per session** keyed by UUID or PID.

**Decision pending.** Probable: UUID per session stored in `~/.jarvis/sessions/<uuid>/`. Each session writes its UUID at start; poller writes the response to `~/.jarvis/sessions/<uuid>/response`; hook reads and clears it.

---

### Q3 — Timeout and Fallback

If the user does not respond within N minutes, what happens?

Options:

- Auto-deny and continue (safe default, unblocks agent).
- Auto-allow (risky, not preferred).
- Block indefinitely (acceptable for interactive sessions, not for background agents).

**Decision pending.** Probable: configurable timeout (default 5 min via `RESPONSE_TIMEOUT` already in `config.env`), then auto-deny with a clear Telegram notification to the user explaining what was denied.

---

### Q4 — Multiple Pending Questions

If two sessions request permission simultaneously, the user must know which notification belongs to which session.

Requirements:
- Each notification must include session context: working directory, tool name, command preview (already sent today).
- Inline keyboard buttons must carry the session UUID so the poller can route correctly.
- Notification format: `[<uuid-short>] ❓ Permiso requerido\nDir: <cwd>\nHerramienta: <tool>\nComando: <cmd>`.

---

### Q5 — Security

Anyone who obtains the bot token and chat ID can send responses. For a personal bot this is low risk, but worth mitigating.

Mitigation: optionally validate that the Telegram `user_id` of the responder matches a configured `ALLOWED_USER_ID`. If the response comes from an unexpected user ID, discard it and notify the session with an error.

---

## Architecture Sketch

### Components for Spinel-02

| Component | Description |
|---|---|
| **poller process** | bash or Python script; calls `getUpdates` in a loop; parses `callback_query` from inline buttons; routes response to the correct session file. |
| **session directory** | `~/.jarvis/sessions/<uuid>/` — one dir per active session; contains `request` (tool + cmd) and `response` (user answer). |
| **notify-permission.sh** (modified) | Generates UUID, sends message with inline keyboard markup, writes UUID to session dir, returns UUID for `wait-for-response.sh`. |
| **wait-for-response.sh** | Called by the hook after `notify-permission.sh`; polls `~/.jarvis/sessions/<uuid>/response` until answer appears or timeout. |
| **inline keyboard markup** | Telegram `InlineKeyboardMarkup` with three buttons: `yes` / `yes always` / `no`, each carrying `callback_data` = `<uuid>:<answer>`. |

### What Spinel-01 Leaves Prepared

- Codebase clean — no orphan code blocking refactor.
- Tokens in environment — no secret handling refactor needed in Spinel-02.
- Paths via `$JARVIS_NOTIFY` — all scripts portable, easy to extend.
- Git history starts here — clean baseline for Spinel-02 diff.

---

## Proposed Implementation Order for Spinel-02

1. Build poller — `bash` + `curl` + `jq`; long-poll `getUpdates`; log raw responses.
2. Build session UUID infrastructure — `~/.jarvis/sessions/<uuid>/`; lifecycle (create, write, read, cleanup).
3. Modify `notify-permission.sh` — add UUID generation, inline keyboard markup, session file write.
4. Build `wait-for-response.sh` — blocking poll with configurable timeout and auto-deny fallback.
5. Test with real Claude Code permission requests — validate full round-trip.
6. Add inline keyboard tap-to-respond UX — confirm buttons render and `callback_query` routes correctly.
7. Add `ALLOWED_USER_ID` gate — validate responder identity; discard unauthorized responses.
