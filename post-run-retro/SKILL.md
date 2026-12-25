---
name: "post-run-retro"
description: "Use after a completed or failed ticket run, build, or workflow to spot friction, blocking, or wasted resources and surface at most one concrete KISS improvement."
---
# Post-Run Reflection (KISS)

Run a quick, disciplined check after any completed or failed ticket run, build, or workflow to continuously improve speed, flow, and resource use.

## 3-Question Check
1. **Friction**: What slowed this run down, failed, went stale, or required manual intervention?
2. **Blocking & flow**: Did anything block another workstream or wait unnecessarily on a restart, lock, missing spec, or manual handoff?
3. **Resources**: Did compute, disk, tokens, or parallel capacity sit idle or get wasted?

## Output Rules (Zero Noise)
- **Clean run = stay quiet**: If the run went smoothly and there is no real, repeatable bottleneck, say nothing to the user. Never invent busywork or write essays.
- **At most one concrete fix**: If you spot a genuine bottleneck, pick the single highest-leverage, minimal (KISS) improvement:
  - If it is a tiny, safe, reversible cleanup already within your remit, note it concisely or log it in the project's learnings/backlog.
  - If it needs a workflow, routine, or architecture change, surface it to the user in 1–2 plain-English sentences (what slowed us down + the simple fix) and ask only when approval is needed.
- Never repeat run details the user already received.
