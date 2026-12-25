---
name: grok-rag
description: "Use when the user asks for the RAG or an executive RAG project status summary across all their bots and Git-backed projects."
---
# Executive RAG Project Summary

Produce a fast-scanning, phone-friendly executive summary of all active projects with Red / Amber / Green (RAG) status.

## 1. Gather live status
When checking multiple bots and tools, run this research in a background executor subagent so the user stays unblocked. Read-only — do not change, send, or schedule anything.
- **Other bots:** Read the recent tail of each teammate bot's transcript (`ReadTranscript`) to get live project status across all bots without waking or messaging them.
- **Git repos & source control:** Check connected Git/source-control tools for active repos, open PRs, failing checks, or active runs.
- **Memory & task lists:** Check durable memory workstreams (`RecallMemory`) and connected task managers (such as Todoist) for upcoming deadlines, overdue items, and waiting decisions.
- **Urgent non-repo items:** Note any security notices, key rotations, deadlines, or stalled personal/business items that genuinely need attention.

## 2. Prioritize and rate
- **Priority:** Lead with projects associated with **Git repositories**. Also surface any **other items that need attention** (urgent risks, imminent deadlines, or blocked decisions).
- **RAG criteria:**
  - 🔴 **Red:** Blocked, overdue, broken, or urgent risk needing immediate action.
  - 🟡 **Amber:** Needs a decision, has an upcoming deadline, or has stalled.
  - 🟢 **Green:** Moving smoothly, or nothing needed right now.
- **Dormant items:** Keep paused or low-priority projects out of the main table; list them in a single brief "Parked / low priority" line if relevant.

## 3. Output format (inline Markdown, phone-friendly)
Keep every cell to one short phrase so it scans quickly on a phone. Do not create a Page unless the user explicitly asks for one.

1. **Headline:** `**Portfolio: X 🔴 · Y 🟡 · Z 🟢**`
2. **Needs you soonest:** Numbered list of the top 1–3 items requiring the user's decision or action soonest (chip any relevant teammate bot with `@BotName`).
3. **RAG table:** Columns `Project | Status | Where it stands | Next step`, ordered 🔴 Red → 🟡 Amber → 🟢 Green, with Git-backed projects first within each status tier.
4. **Parked / low priority:** One short line for paused projects (optional).
5. **Key:** One short line defining 🔴, 🟡, and 🟢.

## Guardrails
- Never fabricate status or dates; if a bot or repo has been quiet, say so plainly.
- Never include secrets, credentials, or sensitive personal/financial numbers.
