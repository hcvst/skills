---
name: new-gitomat-project-with-grok
description: "Use when a conversation has shaped a new software project idea and the owner wants it spun up: settle the name, create the Git repo, initialise it in the software factory (gm), create a dedicated bot, and hand it a complete brief so it can build on its own."
---
# New Gitomat Project with Grok

Turn a finished brainstorm into a running project: a named repo, a factory registration, and a dedicated bot that knows everything it needs to build.

This skill starts where the idea is clear. For the design documents themselves (VISION.md, AGENTS.md, intent, spec), use `spec-first-adversarial-design`.

## Principles
- Talk first, create later. The brainstorm is a conversation; nothing is created until the owner settles the name.
- Keep the owner's decisions visible: name, visibility, autonomy, and anything public.
- Hand off once, completely. The new bot should not need to re-ask what was already agreed.
- Irreversible or public steps (public repos, pushes to `main`, releases, spending) still need the owner's explicit approval.

## Steps

### 1. Brain dump
1. Let the owner describe the idea in their own words, including voice notes. Ask only about choices that change the result.
2. Look at existing tools before proposing to build. Note which fit, which don't (for example, desktop-only browser extensions when the owner works on a phone), and why.
3. Agree the shape in plain English: what the user does, what happens next, what is stored, how agents learn about it, and what is deliberately left out.
4. Write down constraints the owner stated: language, dependencies, hosting, security, phone use, licence.

### 2. Name
1. Offer a few short names that fit the owner's existing naming family.
2. Check each is free in the target GitHub organisation.
3. Wait for the owner to pick. Do not create anything before that.

### 3. Repository
1. Create the repo in the owner's organisation. Default to private unless the owner asked for public.
2. Add the licence the owner prefers (for example MIT).
3. Clone it onto the build machine.

### 4. Factory init
1. Create a working branch (for example `dev`) from the default branch, so `main` stays untouched.
2. Register the project with the factory, for example `gm init <path> --name <project> --branch <working-branch>`.
3. Check the generated workflow file and the factory config entry. Leave generated files uncommitted for the project bot unless the owner wants them committed now.
4. Note any shared factory limits, such as one ticket at a time per project, and other projects that share the same service.

### 5. Dedicated bot
1. Create a bot named after the project, with a short description of its role and standing rules.
2. Send it one complete brief containing:
   - repo URL, visibility, licence, and current commits
   - clone path, working branch, and factory project name
   - the agreed design, constraints, and non-goals from the brainstorm
   - the document order: VISION.md, AGENTS.md, then intent, spec, and plan
   - how much autonomy the owner granted, and what still needs approval
   - how and when to report to the owner
   - shared-machine cautions, such as services not to restart
3. Ask it to start and to report to the owner in its own chat.

### 6. Close the loop
1. Tell the owner what was created, with links to the repo and the bot, and anything left for later (such as making the repo public).
2. Add supervision routines only if the new bot turns out to need them.
