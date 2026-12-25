---
name: "rag"
description: "Grok Bot only: Use when the user asks for the RAG or an executive RAG project status summary across all their bots and Git-backed projects."
---

> **Grok Bot only.** This skill is for Grok Bot. Other agents should not use it.

# Executive RAG Project Summary

Produce a fast-scanning, phone-friendly executive summary of all active projects with Red / Amber / Green (RAG) status, followed by interactive tap-to-pick/skip question cards for the decisions that need the user.

## 1. Gather live status
When checking multiple bots and tools, run this research in a background executor subagent so the user stays unblocked. Read-only — do not change, send, or schedule anything.
- **Other bots:** Read the recent tail of each teammate bot's transcript (`ReadTranscript`) to get live project status across all bots without waking or messaging them.
- **Git repos & source control:** Check connected Git/source-control tools for active repos, open PRs, failing checks, or active runs.
- **Memory:** Check durable memory workstreams (`RecallMemory`) for upcoming deadlines and waiting decisions. Skip personal task managers like Todoist (handled separately).
- **Urgent non-repo items:** Note any security notices, key rotations, deadlines, or stalled personal/business items that genuinely need attention.

## 2. Prioritize and rate
- **Priority:** Lead with projects associated with **Git repositories**. Also surface any **other items that need attention** (urgent risks, imminent deadlines, or blocked decisions).
- **RAG criteria:**
  - 🔴 **Red:** Blocked, overdue, broken, or urgent risk needing immediate action.
  - 🟡 **Amber:** Needs a decision, has an upcoming deadline, or has stalled.
  - 🟢 **Green:** Moving smoothly, or nothing needed right now.
- **Dormant items:** Keep paused or low-priority projects out of the main list; mention them in one brief "Parked" line if relevant.

## 3. Output format (phone-friendly, zero sideways scroll)
Never use wide Markdown tables — they force horizontal scrolling on a phone. Keep the summary vertical, short, and scannable in one chat message (no Page unless asked):

1. **Headline:** `**Portfolio: X 🔴 · Y 🟡 · Z 🟢**`
2. **Vertical RAG list:** Ordered 🔴 Red → 🟡 Amber → 🟢 Green (Git-backed projects first within each tier), one crisp bullet per project:
   - `🔴 **Project** — short status`
   - `🟡 **Project** — short status`
   - `🟢 **Project** — short status`
3. **Parked:** One short line for paused projects (optional).
4. **Key:** One short line defining 🔴, 🟡, and 🟢.

## 4. Prompt for decisions right after
Immediately after sending the RAG summary, follow up with an interactive `SendQuestion` stepped card covering the top 1–4 decisions or unblocks (one clear question per step, concise options, so the user can tap an answer or Skip right on their phone).

## Guardrails
- Never fabricate status or dates; if a bot or repo has been quiet, say so plainly.
- Never include secrets, credentials, or sensitive personal/financial numbers.
