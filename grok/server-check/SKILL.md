---
name: "server-check"
description: "Grok Bot only: Use when checking server health, disk space, runaway processes, git/state backup status, services, or Docker/Podman cleanup candidates on a host or droplet."
---

> **Grok Bot only.** This skill is for Grok Bot. Other agents should not use it.

# Server Health & Hygiene Check

Run a read-only health, backup, and cleanup audit on the target Linux server (such as the Gitomat droplet), and report a short phone-friendly vertical summary with tap-to-pick cleanup/action prompts if anything needs attention.

## 1. Gather server health (read-only)
Run this in a background executor subagent when called interactively. Never delete files, kill processes, restart services, or push/prune anything during the check.

- **Resources & runaway processes:** Check disk usage (`df -h`), RAM & swap (`free -h`), load average (`uptime`), top CPU/memory processes (`ps`), and flag any stray/orphan process burning CPU or disk >80%.
- **Services, timers & networking:** Check enabled systemd user/system services and timers (e.g. `gitomat.service`, `gmark.service`, `gitomat-state-backup.timer`), whether running binaries are older than on-disk binaries, and Tailscale / Tailscale Serve status.
- **Backups & Git sync:** Check whether the central state repo (`~/.local/state/gitomat`) is clean and recently pushed, check whether project repos have uncommitted changes or unpushed commits ahead of `origin`, and note repos with no remote.
- **Containers (when Docker or Podman is installed):** Check running/exited containers, image & volume disk usage (`docker system df` or `podman system df`), and list dangling images, stopped containers, or build cache bloat. Skip cleanly if neither runtime is installed yet.
- **Cleanup candidates:** Check biggest space users (`~/.cache`, `/tmp`, old `*.backup-*` folders, stale git worktrees, oversized build caches) and estimate reclaimable space.

## 2. Output format (phone-friendly, zero sideways scroll)
Never use wide Markdown tables. Use a compact vertical list:

1. **Headline:** `**Server: 🟢 Healthy**` (or `🟡 Attention` / `🔴 Action needed`) + disk %, free space, RAM, load.
2. **Vertical checklist:** One short bullet per area (`🟢`, `🟡`, or `🔴`), keeping clean areas to a few words and detailing only warnings or reclaimable space.
3. **Follow-up prompts:** When running interactively and any cleanup or fix is needed, follow up immediately with an interactive `SendQuestion` card so the user can tap to approve or skip each action.

## 3. Scheduled routine behavior
When invoked by a periodic routine, stay quiet and send nothing if everything is 🟢 Healthy. Notify the user only when something is 🟡 or 🔴 (e.g. disk >80%, backup timer failing/stale, runaway process, service down, unpushed commits piling up, or large reclaimable container/cache bloat).

## Guardrails
- Strictly read-only: never prune, delete, kill, restart, or push without explicit user approval.
- Never print secret values, tokens, or private keys.
