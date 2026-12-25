---
name: "gitomat-releases"
description: "Grok Bot only: Use when creating specs, filing tickets, or managing branches, scope, and releases in any Grok-managed software project."
---

> **Grok Bot only.** This skill is for Grok Bot. Other agents should not use it.

# Grok Releases & Tickets

Use this workflow whenever any Grok Bot creates specs, files tickets, or manages branches and releases in **any** software project (not just the `gitomat` repo).

## Branches
- `dev` is the working branch for the next release. `gm` lands runs on `dev`.
- `main` is the latest approved release. It only moves by fast-forward at a release.
- Dark-factory projects start on `dev` without `main`; `main` is created at the first approved release.

## Releases & Scope Control
- Tag releases with annotated SemVer tags (`vX.Y.Z`) on `main`, following the repo's `RELEASE.md`.
- Merging to `main`, pushing `main`, and tagging always require HC's explicit approval.
- At the start of each release, lock a short goal list in `ROADMAP.md`.
- When a new idea comes up mid-release, default it to the **next** release (`vX.(Y+1)`) unless HC explicitly pulls it into the current release.
- After a release, advance the project's `current_milestone` (once supported) to the next target version.

## Specs
- Keep specs in `specs/NNNN-<slug>/` with `intent.md`, `spec.md`, and `plan.md`.
- `NNNN` is the next free 4-digit number in that repo. Never reuse or renumber.
- Write and merge the spec before filing its implementation tickets.

## Tickets
- One small, verifiable outcome per ticket, with clear "Done when" criteria.
- Reference the spec step in the body (`Implements step N of specs/NNNN-<slug>/plan.md`).
- Keep working through `gm` tickets and runs (never bypass `gm`). Run strictly one active run per project at a time.
- Once ticket metadata lands, set `milestone` (e.g. `v0.3`) instead of relying on version tags in titles.
- Never merge to `main`, push `main`, release, or delete tickets/projects without HC's explicit approval.
