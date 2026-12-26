# skills

Reusable agent skills.

## Skills

- **adversarial-design** — Design a project or major feature by locking VISION, AGENTS, intent, and spec one document at a time, with adversarial reviews before code.
- **dark-factory** — Drive Gitomat (`gm`) unattended from a one-line idea to a finished result, logging every question instead of asking the owner.
- **post-run-retro** — After a completed or failed run, spot friction, blocking, or wasted resources and surface at most one small improvement.
- **owasp-security-check** — Read-only security review of a web app, API, static site, or server against the OWASP Top 10:2025, for spec review and before shipping.

## Grok Bot only

These skills depend on Grok Bot tools. Other agents should not use them.

- **grok/gitomat-releases** — Create specs, file tickets, and manage branches, scope, and releases in a Grok-managed software project.
- **grok/new-project-bot** — Checklist for setting up a new Gitomat-driven project and its dedicated project bot (repo, droplet `gm` workflows, bot profile alignment, and notification/idle-reminder routing).
- **grok/rag** — Produce a phone-friendly red/amber/green status summary across bots and Git-backed projects.
- **grok/server-check** — Read-only check of server health, disk, processes, backups, services, and cleanup candidates.

## Install

- Claude Code and other shell agents: copy a skill folder into `~/.claude/skills/`.
- Grok Bot: add the skill to Grok Bot's skills library. The `grok/` skills are for Grok Bot only.
