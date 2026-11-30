# Harness-Style Cross-AI Governance (Stage 4 Reference)

Read this file **once at Stage 4** before writing or updating governance files in the target repo.

## Principles

1. **`AGENTS.md` is a map, not a manual** — target **≤120 lines**. Product rules live in `docs/*.md`; do not paste `references/*.md` or full pillar sections into `AGENTS.md`.
2. **One path story** — blueprint specs live under `docs/` (`docs/design.md`, `docs/ARCHITECTURE.md`, `docs/BACKEND.md`) unless the whole repo already uses legacy root paths consistently (then document that single exception here).
3. **Verify before done** — no task is complete until relevant automated checks and (for UI) a user-path check have passed.
4. **Multi-session memory** — `docs/progress.md` is the handoff note between chats; update it when starting and ending substantive work.
5. **Learned rules** — if the same mistake happens twice, encode it in lint/CI, `AGENTS.md`, or the right `docs/*.md` section; do not only explain in chat.
6. **AI products (optional)** — if the app calls LLMs, RAG, or agents, add the short **AI product habits** block below to `AGENTS.md` and put depth in `docs/ARCHITECTURE.md` / `docs/BACKEND.md`. Never paste `references/ai-product-primer.md` into `AGENTS.md`.

---

## AI product habits (add to `AGENTS.md` only when LLM/RAG/agents are in scope)

```markdown
## AI product habits (pointer)

Full design: `docs/ARCHITECTURE.md` (AI components, data flow). Security & evals: `docs/BACKEND.md`.

- Climb **prompt → RAG → fine-tune**; use a **fixed workflow** unless the path is truly unpredictable.
- **Test retrieval first** on RAG changes; most failures are missing chunks, not bad answers.
- **Eval gate:** run the project’s eval set before shipping prompt/model/index changes; must beat last baseline.
- **Tools:** few, well-described, least privilege; confirm before risky or costly actions.
- **Log** cost, latency, and retrieval ids; redact secrets and sensitive PII from logs.
```

---

## `AGENTS.md` template (fill only sections that apply)

Preserve any pre-existing project sections outside this block. Surgical merge, do not wipe custom content.

```markdown
# Agent instructions

## Blueprint docs (read before planning or editing)

| Doc | Use when |
| --- | --- |
| `docs/design.md` | UI, layout, tokens, copy, motion, conversion |
| `docs/ARCHITECTURE.md` | Folders, modules, imports, APIs, Docker, infra |
| `docs/BACKEND.md` | Auth, permissions, DB, queues, security |

Read every doc that applies to the task **before** changing code. When a locked decision changes, update that doc in the **same** change.

## Run, build, and test

<!-- Replace with real commands from manifests / docs/ARCHITECTURE.md -->
- Install: `…`
- Dev: `…`
- Test: `…`
- Lint / typecheck: `…`

## Canonical paths

- Specs: `docs/design.md`, `docs/ARCHITECTURE.md`, `docs/BACKEND.md`
- Session handoff: `docs/progress.md`
- Governance: this file, `.agents/rules/`, `.cursor/rules/`, `CLAUDE.md`

## Non-negotiables (pointers only)

<!-- ≤5 bullets per active pillar — no pasted spec text -->

### Design (if `docs/design.md` exists)
- See `docs/design.md` for palette, type, hierarchy, HIG/WCAG gates, and motion cleanup.

### Architecture (if `docs/ARCHITECTURE.md` exists)
- See **Where does new code go?** and import-boundary rules in `docs/ARCHITECTURE.md`.

### Backend (if `docs/BACKEND.md` exists)
- See auth, permissions, concurrency, and OWASP sections in `docs/BACKEND.md`.

## Verification before done

Do not mark work complete until:

1. **Automated:** relevant tests, linter, and typecheck pass (run the commands above).
2. **UI / product flows:** exercise the changed flow like a user (navigation, submit, error states) when the task touches the interface.
3. **Runtime hygiene:** for async, animation, or DB work, satisfy the memory / race / pool checklist in `docs/design.md` (and architecture/backend companions if present).

## Multi-session workflow

1. At session start: read this file and `docs/progress.md`.
2. Work **one feature or fix** at a time — finish, verify, commit, then update `docs/progress.md`.
3. At session end: update **Done**, **Next**, and **Blocked** in `docs/progress.md`.

## When something breaks twice

If a human or review flags the same issue again: add a lint rule, test, or a short bullet under **Learned rules** below (and in the right `docs/*.md` if it is a product rule).

## Learned rules

<!-- Empty at first; append only after real failures or reviews — one line each -->

## Shared runtime gates (summary)

Full detail: `docs/design.md` (memory leaks, races, connection pools). In short:

- Clean up listeners, timers, animations, and connections on teardown.
- Ignore stale async results; never update unmounted UI.
- Bounded pools, timeouts, release on success and failure, graceful shutdown.

## Permissions

| OK without asking | Ask the human first | Never |
| --- | --- | --- |
| Read/search repo, run tests and linters | Install deps, git push, deploy, spend money, message third parties | Production data, secrets, destructive prod commands |
```

---

## `docs/progress.md` template (create if missing at Stage 4)

```markdown
# Agent progress handoff

Updated: <!-- ISO date -->

## Done

- …

## Next

- …

## Blocked / needs human

- …

## Notes for the next session

- …
```

---

## Always-on rules (in addition to pillar `read-*` rules)

Create **both** of these on every Stage 4 run:

**`.agents/rules/session-harness.md`**

```markdown
---
trigger: always_on
---
At session start read `AGENTS.md` and `docs/progress.md`. At session end update `docs/progress.md`. Do not mark tasks done until `AGENTS.md` verification steps pass.
```

**`.cursor/rules/session-harness.mdc`**

```markdown
---
description: Read AGENTS.md and docs/progress.md; verify before done; update progress on exit.
alwaysApply: true
---
At session start read `AGENTS.md` and `docs/progress.md`. At session end update `docs/progress.md`. Do not mark tasks done until `AGENTS.md` verification steps pass.
```

Pillar rules (`.agents/rules/read-design.md`, etc.) stay unchanged — they point agents at the right `docs/*.md` file for depth.

---

## Stage 4 agent checklist

- [ ] `AGENTS.md` ≤120 lines; no duplicated pillar spec text
- [ ] `docs/progress.md` exists
- [ ] `CLAUDE.md` is thin pointer only
- [ ] Active `read-*` pillar rules + `session-harness` rules in `.agents/rules/` and `.cursor/rules/`
- [ ] If the product uses LLM/RAG/agents: **AI product habits** section present (pointers only; details in `docs/*.md`)
- [ ] All paths agree with the reconciliation table in `SKILL.md`