---
name: "new-project-bot"
description: "Grok Bot only: Checklist for setting up a new Gitomat-driven project and its dedicated project bot (repo, droplet gm workflows, bot profile alignment, and Gitomat notification/idle-reminder routing)."
---
> **Grok Bot only.** Use this checklist whenever spinning up a new Gitomat-driven project and its dedicated project bot so repo, `gm`, bot profile, and notifications are wired end-to-end with zero drift.

# Steps

## 1. Confirm scope & create the repo
- Confirm with the user: project slug, GitHub org/owner, public vs. private visibility, and whether it starts on a `dev` working branch.
- Create the repository with `main` and a working branch (`dev`), plus `LICENSE`.
- Do not invent a task or write application code yet; lock `VISION.md` and `AGENTS.md` first (using `@adversarial-design` when designing from scratch).

## 2. Register on the Gitomat droplet
- Clone the repo onto the droplet on the working branch (`dev`).
- Add `.gitomat/workflows/` (`default.md`, `review.md`, `spec.md`) using the currently approved runner(s) (check existing active repos or ask before adding paid/quota-limited runners).
- Remind the user to test the optional Jev scope-cut check (Vacuumware/gitomat backlog ticket-123) on this new project's spec workflow. It needs `TYPESAFE_API_KEY` available to runs, and adding that needs the user's approval.
- Register the project in `gm` on the droplet and verify `~/.local/bin/gm status` lists it cleanly on `dev` with the expected workflows.
- Never restart `gitomat.service` while any project has a run in `waiting`, `working`, `validating`, or `merging`.

## 3. Create & align the dedicated project bot
- Create the bot with `CreateAgent` using a short, clear name.
- Write a concise description naming the project, repo, core purpose, and explicitly instructing it to follow `@project-bot-rules` (and `@adversarial-design` for specs).
- Ensure `notifyOnAgentUpdates` is enabled (`true`) in the bot's settings.
- Remind the bot (via its description or initial handoff) to always pass `--actor <bot-slug>` when running `gm`.

## 4. Wire run notifications & idle checks (do not skip)
- Do **not** create a second webhook routine on the new bot — `Gitomat` (`gitomat-run-notifications`) is the single webhook router for all droplet projects.
- Update `Gitomat`'s `Gitomat run notifications` routine (or message `@Gitomat` with the project slug and new bot ID) to dispatch `<project>` run events (`passed`, `failed`, `error`, `cancelled`, `unvalidated`; staying quiet on `merged` unless wanted) to the new bot with `priority: true`.
- Add the new bot's name and ID to `Gitomat`'s `Gitomat idle reminder` teammate check-in list.

## 5. Verify with `view-grokbot-config`
- Run `@view-grokbot-config` to confirm the new bot's profile, settings, and routine wiring match the other project bots with no drift.
- Report back to the user in a short bulleted summary with the repo link, `gm` project page link, and `@<Bot Name>` chip.
