---
name: spec-first-adversarial-design
description: "Use when designing a new software project or major feature from scratch: locks VISION.md, AGENTS.md, intent.md, and spec.md one doc at a time with plain-English walkthroughs, bloat cutting, and isolated multi-model devil's advocate reviews before writing code."
---
# Spec-First Adversarial Design

Design a software project or major feature by locking four crisp documents one at a time, cutting unnecessary magic, and stress-testing every contract with independent reviewers before writing implementation code.

## Core Principles
- **Goal, Constitution, Veto**: Separate *what we want* (`VISION.md`), *how we build* (`AGENTS.md`), and *explicit human gates* before irreversible actions.
- **Minimal, boring, zero magic**: Prefer standard libraries, plain-text inspectable state, and explicit commands over clever background automation. Surface state clearly instead of silently deleting or mutating things behind the scenes.
- **Human understanding is mandatory**: Never ask the human to rubber-stamp jargon. Explain system-level mechanics, failure modes, and trade-offs in plain English (use small diagrams when helpful).
- **Separate verified facts from guesses**: When a tool flag, OS behavior, or sandbox rule is uncertain, run a quick isolated test on the target environment before putting it in the spec.
- **Stay read-only until locked**: Draft and iterate in staging files; do not modify or push to the repository until the human explicitly approves.

## Steps

### 1. Work One Document at a Time (in Order)
Lock each document completely before drafting the next:
1. **`VISION.md`** — High-level goal, core philosophy, and **permanent non-goals** (what the project will never do, distinct from items merely deferred to a later version).
2. **`AGENTS.md`** — Engineering constitution: dependency/license rules, single-source-of-truth data paths, code readability, and commenting rules (comments explain only current state and non-obvious *why* — never restate obvious code and never include chat or code-evolution history).
3. **`intent.md`** — Product-level scope for the milestone: operating model, core capabilities, explicit out-of-scope list, and concrete, testable success criteria (short enough to read in ~3 minutes).
4. **`spec.md`** — Implementation-grade contract: filesystem/data schemas, state machine, concurrency/locking, crash-recovery reconciliation (enumerating every multi-step write), external tool/runner invocations, security boundaries, and offline test plan.

### 2. Draft & Walk Through with the Human
For each document:
1. Write a clean staging draft aligned with all previously locked documents.
2. Present a crisp, plain-English walkthrough highlighting concrete trade-offs and only the genuine judgment calls that belong to the human.
3. Challenge every added flag, field, or background behavior: if a simpler explicit action works just as well, cut the extra surface area.

### 3. Run Isolated Multi-Model Devil's Advocate Review
Once the human is happy with the draft direction:
1. Give **two independent reviewers** (e.g., two different model families/CLIs) the locked upstream docs plus the current draft, **in isolation** (neither sees the other's review). Run sequentially if on a memory-constrained machine.
2. Instruct each reviewer to act as a skeptical staff engineer trying to break the design:
   - Contradictions across documents.
   - Real concurrency, crash-recovery, filesystem, security, or tool-integration bugs.
   - Over-engineering or bloat that can be cut while staying faithful to `intent.md`.
   - Concrete, minimal fixes required before locking.
3. Keep verbatim review outputs saved for reference.

### 4. Run Round 2 Cross-Discussion (No Forced Consensus)
For complex specs (`spec.md` or major architecture changes):
1. Share both Round 1 reviews with each reviewer in turn so they can critique each other's points — confirming genuine bugs and pushing back on overblown nitpicks.
2. Synthesize for the human:
   - What both agree is solid.
   - Real bugs/edge cases to fold in.
   - Bloat/simplifications to cut.
   - Any open judgment calls with a clear recommendation on each.

### 5. Lock & Advance
1. Apply only the fixes the human agrees with, keeping upstream docs in sync if any rule changed.
2. Once all four documents are locked and approved, write them to the repository and proceed to the implementation plan (`plan.md`) and coding.
