<div align="center">

# Project Blueprint

**One skill. Three pillars. Zero drift.**

Turn any AI coding assistant into a coordinated **Product Designer**, **Software Architect**, and **Backend & Security Engineer** — from a single approval-gated workflow.

<br>

[![Skill](https://img.shields.io/badge/Type-Agent%20Skill-6366f1?style=for-the-badge)](SKILL.md)
[![Pillars](https://img.shields.io/badge/Pillars-3-0ea5e9?style=for-the-badge)](#what-you-get)
[![Agents](https://img.shields.io/badge/Works%20with-Cursor%20%7C%20Claude%20%7C%20Codex%20%7C%20Antigravity%20%7C%20Copilot-22c55e?style=for-the-badge)](#install-cli)

<br>

| | |
|:---:|:---:|
| **Greenfield** — plan a brand-new product | **Existing repo** — audit & align what you have |
| **Full run** — all 3 pillars + governance | **Single pillar** — design, architecture, or backend only |

</div>

---

## At a glance

<table>
<tr>
<td width="50%" valign="top">

### The problem

AI agents **guess** brand, folder layout, auth, and security. Each chat starts fresh. Docs contradict each other.

</td>
<td width="50%" valign="top">

### The fix

**Project Blueprint** inspects your repo, asks what’s missing, shows **2–3 options with pros & cons**, waits for **your pick**, then writes locked specs to `docs/` and installs **cross-AI rules** so every future session stays aligned.

</td>
</tr>
</table>

---

## Install (CLI)

Pick **one** command for your OS. You need [Git](https://git-scm.com/downloads) installed.

### Windows (PowerShell)

```powershell
# Interactive (recommended) — clone repo first, then:
git clone https://github.com/calci07/project-blueprint.git
cd project-blueprint
.\scripts\install.ps1

# Or non-interactive:
.\scripts\install.ps1 -Target Cursor -Scope Global

# Install into the app you are building (current folder):
cd C:\path\to\your-app
git clone https://github.com/calci07/project-blueprint.git $env:TEMP\project-blueprint
& "$env:TEMP\project-blueprint\scripts\install.ps1" -Target Workspace -Scope Project -ProjectDir (Get-Location).Path
```

| Target | Where it lands |
| --- | --- |
| `Antigravity` | `%USERPROFILE%\.gemini\config\skills\project-blueprint` |
| `Claude` | `%USERPROFILE%\.claude\skills\project-blueprint` |
| `Cursor` | `%USERPROFILE%\.cursor\skills\project-blueprint` |
| `Codex` | `%USERPROFILE%\.codex\skills\project-blueprint` |
| `Workspace` | `.\.agents\skills\project-blueprint` (this repo) |
| `AllGlobal` | All four global folders above |

### macOS / Linux / WSL (Terminal)

```bash
# Interactive (recommended)
git clone https://github.com/calci07/project-blueprint.git
cd project-blueprint
chmod +x scripts/install.sh
./scripts/install.sh

# Non-interactive examples
./scripts/install.sh --target cursor --scope global
./scripts/install.sh --target workspace --scope project --project-dir /path/to/your-app

# One-liner (runs installer from GitHub; read scripts/install.sh first if you prefer)
curl -fsSL https://raw.githubusercontent.com/calci07/project-blueprint/main/scripts/install.sh | sh -s -- --target cursor --scope global
```

### Windows one-liner (PowerShell 7+)

```powershell
git clone --depth 1 https://github.com/calci07/project-blueprint.git $env:TEMP\project-blueprint
& "$env:TEMP\project-blueprint\scripts\install.ps1" -Target Cursor -Scope Global
```

*(On Windows PowerShell 5.1, use the interactive clone + `.\scripts\install.ps1` flow above.)*

| Target | Where it lands |
| --- | --- |
| `antigravity` | `~/.gemini/config/skills/project-blueprint` |
| `claude` | `~/.claude/skills/project-blueprint` |
| `cursor` | `~/.cursor/skills/project-blueprint` |
| `codex` | `~/.codex/skills/project-blueprint` |
| `workspace` | `./.agents/skills/project-blueprint` |
| `all-global` | All global folders above |

**Update later:** `cd` into the installed folder and run `git pull`, or re-run the installer (it pulls if the folder already exists).

**Manual clone** (same result, no script): see [Manual install](#manual-install) below.

---

## How it works (system view)

Same idea as a load-balanced app: **one entry point**, **stateless stage workers**, **shared stores** everyone reads and writes.

Diagrams use **vertical layout** and **default GitHub colors** so labels stay readable and wide charts do not trigger as much overlap from the Mermaid toolbar.

### Entry → stages → governance

```mermaid
%%{init: {'theme': 'default', 'themeVariables': {'fontSize': '18px', 'fontFamily': 'trebuchet ms'}, 'flowchart': {'nodeSpacing': 28, 'rankSpacing': 40}}%%
flowchart TB
    U["YOU — prompt and approvals"]
    LB["PHASE 0 + SKILL.md — inspect, route, ask"]
    S1["STAGE 1 — Frontend design"]
    S2["STAGE 2 — Architecture"]
    S3["STAGE 3 — Backend and security"]
    S4["STAGE 4 — Governance rules"]
    G["AGENTS.md + Cursor / Antigravity rules"]

    U --> LB
    LB --> S1
    S1 --> S2
    S2 --> S3
    S3 --> S4
    S4 --> G
```

<br>

### Shared stores (every stage reads the same references, writes your docs)

```mermaid
%%{init: {'theme': 'default', 'themeVariables': {'fontSize': '18px'}, 'flowchart': {'nodeSpacing': 24, 'rankSpacing': 36}}%%
flowchart TB
    subgraph STAGES["Stateless stages"]
        direction TB
        A["Stage 1 Design"]
        B["Stage 2 Architecture"]
        C["Stage 3 Backend"]
    end

    REF[("references/ — expert rulebooks")]
    DOC[("docs/ — your locked specs")]

    A --> REF
    B --> REF
    C --> REF
    A --> DOC
    B --> DOC
    C --> DOC
```

| Piece | Role |
| --- | --- |
| **You** | Say what you want; answer grouped questions; **approve** each gate. |
| **Phase 0 + `SKILL.md`** | Load balancer: scans the workspace, picks greenfield vs audit, routes full or single-pillar run. |
| **Stages 1–4** | Stateless workers — each loads only the reference files it needs (progressive disclosure). |
| **`references/`** | Shared session store — full verbatim specs (HIG, C4, OWASP, governance templates). |
| **`docs/`** | Database — your project’s locked decisions, reconciled across pillars. |
| **Governance** | Rules engine — `AGENTS.md`, `CLAUDE.md`, `.cursor/rules/`, `.agents/rules/` keep all agents on the same map. |

---

## Step by step (full 3-pillar run)

```mermaid
%%{init: {'theme': 'default', 'themeVariables': {'fontSize': '18px'}, 'flowchart': {'nodeSpacing': 30, 'rankSpacing': 45}}%%
flowchart TB
    P0["PHASE 0 — Scan repo, read docs, ask missing context"]
    S1["STAGE 1 — Palettes, typography, section map"]
    G1["GATE — You approve choices"]
    D1["WRITE docs/design.md"]
    S2["STAGE 2 — Repo, API, runtime, C4"]
    G2["GATE — You approve choices"]
    D2["WRITE docs/ARCHITECTURE.md"]
    S3["STAGE 3 — Auth, DB, OWASP, queues"]
    G3["GATE — You approve choices"]
    D3["WRITE docs/BACKEND.md"]
    S4["STAGE 4 — AGENTS.md, progress.md, rules"]
    DONE["DONE — Day-2 coding stays aligned"]

    P0 --> S1 --> G1 --> D1 --> S2 --> G2 --> D2 --> S3 --> G3 --> D3 --> S4 --> DONE
```

<br>

### Phase 0 — Always first

1. Detect **greenfield** vs **existing** codebase (manifests, folders, migrations, current docs).
2. Read any existing `docs/design.md`, `docs/ARCHITECTURE.md`, `docs/BACKEND.md`, `AGENTS.md` **before** suggesting changes.
3. Summarize findings in a few bullets.
4. Ask **grouped questions** only for gaps: product goal, ideal client, stack, local Docker vs cloud, compliance, scale tier, AI surface (chat / RAG / agents).
5. **Stop and wait** — no files until you answer.

### Stage 1 — Frontend design & Apple HIG → `docs/design.md`

1. Load [`references/design-spec.md`](references/design-spec.md) (and [`motion-product-ui.md`](references/motion-product-ui.md) if the product has app chrome).
2. Propose **2–3 color palettes** (60/30/10, WCAG, dark mode) with **pros & cons**.
3. Propose **2–3 typography pairings** with **pros & cons**.
4. Propose section & folder map aligned with architecture when it exists.
5. **Wait for your choices** → write full `docs/design.md` to disk (not a giant chat dump).

### Stage 2 — System architecture → `docs/ARCHITECTURE.md`

1. Load [`references/architecture-spec.md`](references/architecture-spec.md); optional [`ai-product-primer.md`](references/ai-product-primer.md) / [`system-design-in-five-pages.md`](references/system-design-in-five-pages.md) when in scope.
2. Read `docs/design.md`; ask any remaining architecture questionnaire items.
3. Propose repo strategy, frontend/backend patterns, API contracts, runtime/Docker — **pros & cons**.
4. **Wait for approval** → write `docs/ARCHITECTURE.md` (C4, production tree, import boundaries, cheat sheet).
5. **Reconcile** folder paths in `docs/design.md` if the tree changed.

### Stage 3 — Backend & security → `docs/BACKEND.md`

1. Load [`references/backend-spec.md`](references/backend-spec.md).
2. **Greenfield:** auth, RBAC/ABAC, DB concurrency, caching/queues — options with **pros & cons**.  
   **Audit:** severity-ranked report (`Critical` → `Low`) with file paths, then upgrade options.
3. **Wait for approval** → write `docs/BACKEND.md` (OWASP pillars, verification checklist).

### Stage 4 — Cross-AI governance

1. Load [`references/harness-governance.md`](references/harness-governance.md).
2. Write map-style **`AGENTS.md`** (≤120 lines + Liquid glass cookbook).
3. Create **`docs/progress.md`** for multi-session handoff.
4. Thin **`CLAUDE.md`**, pillar **`read-*`** rules, **`session-harness`** rules for Cursor & Antigravity.

---

## Try it (copy-paste prompts)

### Scenario A — New SaaS app (greenfield)

Open your project in **Cursor**, **Claude Code**, or **Antigravity**, then say:

> **Use the `project-blueprint` skill to plan this product from scratch.**

**What your AI should do next (conversation, not code yet):**

| Step | AI behavior | You do |
| --- | --- | --- |
| 1 | Lists what it found in the repo (empty / early files / stack hints). | Skim the summary. |
| 2 | Asks about **what you’re building**, **who it’s for**, **primary action** (signup, buy, book), **brand feel**, **stack preference**, **deploy** (local Docker vs cloud), **compliance**. | Answer in one message — bullet replies are fine. |
| 3 | **Stage 1:** Shows palette A/B/C and font pairings with pros & cons. | Reply e.g. *“Palette B + font pairing 2, proceed.”* |
| 4 | Writes `docs/design.md`, asks to continue to architecture. | *“Yes.”* |
| 5 | **Stage 2:** Monorepo vs polyrepo, Next.js pattern, API style, etc. | Pick one option. |
| 6 | Writes `docs/ARCHITECTURE.md`, syncs design folder map. | Continue. |
| 7 | **Stage 3:** Sessions vs JWT, Redis vs in-process cache, idempotency strategy. | Pick one option. |
| 8 | Writes `docs/BACKEND.md` + governance files. | Start building features — agents read `docs/` automatically. |

**Example product answers (fictional “FlowBoard”):**

```text
Product: Async project board for remote agencies.
Ideal client: 10–50 person creative agencies.
CTA: Start free trial.
Feel: Calm, premium, not “startup loud.”
Stack: Next.js + PostgreSQL, Docker locally, AWS later.
Compliance: Standard SaaS; no HIPAA.
AI: None for v1.
Scale: Cloud growth in year 2; not HA on day one.
```

### Scenario B — Existing repo (backend audit)

> **Use `project-blueprint` to audit my backend and create `docs/BACKEND.md`.**

The agent inspects routes, auth, queries, and Docker, cross-reads existing architecture/design docs, delivers a **severity-ranked audit**, proposes fixes with pros & cons, and only writes `docs/BACKEND.md` after you approve.

### Scenario C — One pillar only

| Goal | Prompt |
| --- | --- |
| Design only | *Run `project-blueprint` for frontend design and set up `docs/design.md`.* |
| Architecture only | *Run `project-blueprint` to design `docs/ARCHITECTURE.md` for this repo.* |
| Backend only | *Run `project-blueprint` for auth, permissions, and concurrency in `docs/BACKEND.md`.* |
| Sync rules | *Use `project-blueprint` to sync `AGENTS.md`, `CLAUDE.md`, and Cursor/Antigravity rules with our docs.* |

### After the blueprint — day-2 coding

You **do not** need to re-invoke the skill for normal work. Always-on rules tell every agent to read `docs/*.md` before editing and to update specs when decisions change.

**Liquid glass only?** Copy the [Liquid glass](AGENTS.md) section from [`AGENTS.md`](AGENTS.md) into your app — no full blueprint required.

---

## What you get

<div align="center">

| Deliverable | What’s inside |
| --- | --- |
| [`docs/design.md`](references/design-spec.md) | Brand, conversion hierarchy, tokens, Apple HIG, WCAG 2.2 AA, motion, folder map |
| [`docs/ARCHITECTURE.md`](references/architecture-spec.md) | ADRs, C4, production tree, import boundaries, Docker, “where does new code go?” |
| [`docs/BACKEND.md`](references/backend-spec.md) | Auth, RBAC/ABAC, concurrency playbook, OWASP, caches/queues, verify checklist |
| `AGENTS.md` | Short map + verify-before-done + Liquid glass appendix |
| `docs/progress.md` | Done / next / blocked between chats |
| `.cursor/rules/` + `.agents/rules/` | Always-on `read-design`, `read-architecture`, `read-backend`, `session-harness` |

</div>

```mermaid
%%{init: {'theme': 'default', 'themeVariables': {'fontSize': '18px'}, 'flowchart': {'rankSpacing': 50}}%%
flowchart TB
    PB["PROJECT BLUEPRINT"]
    D["Design — Apple HIG, WCAG, conversion"]
    A["Architecture — C4, monorepo, CI boundaries"]
    B["Backend — OWASP, RBAC, concurrency"]
    V["Governance — AGENTS.md, progress, rules"]
    PB --> D
    PB --> A
    PB --> B
    PB --> V
```

<br>

---

## Data flow (what touches what)

```mermaid
%%{init: {'theme': 'default', 'themeVariables': {'fontSize': '17px', 'actorFontSize': '17px', 'noteFontSize': '15px', 'messageFontSize': '16px'}, 'sequence': {'actorMargin': 80, 'messageMargin': 45}}%%
sequenceDiagram
    participant You
    participant Skill as SKILL.md
    participant Docs as docs/

    You->>Skill: Use project-blueprint
    Skill->>You: Questions then options
    You->>Skill: Answers and approvals
    Skill->>Docs: Write locked specs + rules
    Note over You,Docs: Later sessions read docs/ before every edit
```

<br>

---

### Manual install

Use when you do not want the installer script.

<details>
<summary><b>Windows — PowerShell</b></summary>

```powershell
# Cursor (global)
git clone https://github.com/calci07/project-blueprint.git "$env:USERPROFILE\.cursor\skills\project-blueprint"

# Claude Code (global)
git clone https://github.com/calci07/project-blueprint.git "$env:USERPROFILE\.claude\skills\project-blueprint"

# Antigravity (global)
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.gemini\config\skills" | Out-Null
git clone https://github.com/calci07/project-blueprint.git "$env:USERPROFILE\.gemini\config\skills\project-blueprint"

# This repo only (from your app root)
New-Item -ItemType Directory -Force -Path ".agents\skills" | Out-Null
git clone https://github.com/calci07/project-blueprint.git ".agents\skills\project-blueprint"
```

</details>

<details>
<summary><b>macOS / Linux — Terminal</b></summary>

```bash
# Cursor (global)
git clone https://github.com/calci07/project-blueprint.git ~/.cursor/skills/project-blueprint

# Claude Code (global)
git clone https://github.com/calci07/project-blueprint.git ~/.claude/skills/project-blueprint

# Antigravity (global)
mkdir -p ~/.gemini/config/skills
git clone https://github.com/calci07/project-blueprint.git ~/.gemini/config/skills/project-blueprint

# This repo only (from your app root)
mkdir -p .agents/skills
git clone https://github.com/calci07/project-blueprint.git .agents/skills/project-blueprint
```

</details>

---

## Repo layout

```text
project-blueprint/
├── SKILL.md                 # Workflow, gates, reconciliation table
├── README.md                # You are here
├── scripts/
│   ├── install.ps1          # Windows installer
│   └── install.sh           # macOS / Linux / WSL installer
├── AGENTS.md                # Liquid glass snippet (copied into apps at Stage 4)
└── references/              # Full specs — loaded on demand (not summarized away)
    ├── design-spec.md
    ├── architecture-spec.md
    ├── backend-spec.md
    ├── harness-governance.md
    ├── motion-product-ui.md      # optional — SaaS / app UI motion
    ├── ai-product-primer.md      # optional — LLM / RAG / agents
    └── system-design-in-five-pages.md  # optional — scale beyond local-only
```

**Progressive disclosure:** `SKILL.md` stays lean in the skill list. When a stage runs, the agent reads the matching `references/*.md` file **in full**.

---

## Golden rules (non-negotiable)

| Rule | Why |
| --- | --- |
| **Approve before write** | No `docs/` files until you pick an option. |
| **Inspect before ask** | Repo + existing docs first; questions only for gaps. |
| **One path story** | Specs live in `docs/`; design ↔ architecture paths stay synced. |
| **Map, not manual** | `AGENTS.md` points at `docs/`; pillar depth stays in pillar files. |
| **Verify before done** | Harness rules require real lint/test/user-path checks. |

<details>
<summary><b>Reconciliation table</b> (how the three pillars stay conflict-free)</summary>

| Concern | Unified standard |
| --- | --- |
| Spec locations | `docs/design.md`, `docs/ARCHITECTURE.md`, `docs/BACKEND.md` (+ `docs/adr/` if needed) |
| Delivery | Write to disk after approval; no giant chat paste unless you ask |
| Shared paths | `sections/`, `features/`, `shared/tokens`, `shared/ui` aligned across design + architecture |
| Runtime gates | Full checklist in `docs/design.md`; short pointer in `AGENTS.md` |
| AI / scale extras | Optional primers in Stages 2–3; short habit pointers in `AGENTS.md` at Stage 4 |

</details>

---

<details>
<summary><b>Full capabilities — Design pillar</b> (encoded in <code>references/design-spec.md</code>)</summary>

- **Apple HIG:** clarity, materials, Dynamic Type, SF Symbols, safe areas, RTL, print, multimodal input  
- **Conversion science:** 3 page jobs (explain → trust → action), F-scan hierarchy, solid CTAs  
- **WCAG 2.2 AA+:** contrast, targets, landmarks, reduced motion/transparency  
- **Motion stack:** GSAP, ScrollTrigger, Lenis, Three.js — with mandatory teardown  
- **Research workflow:** Mobbin MCP, Land-book, Apple HIG, Figma boards when available  
- **12 core product patterns** + **10 specialized modules** (XR, Pay, Wallet, etc.) when in scope  

</details>

<details>
<summary><b>Full capabilities — Architecture pillar</b> (<code>references/architecture-spec.md</code>)</summary>

- **Frontend patterns:** feature folders, FSD, App Router colocation, local-first sync, islands, Tauri/Electron/Expo shells  
- **Backend patterns:** modular monolith, hexagonal, DDD, event-driven/CQRS, proportionate microservices  
- **Contracts:** OpenAPI, tRPC, GraphQL, gRPC — single source of truth  
- **CI boundaries:** eslint-plugin-boundaries, import-linter, depguard, ArchUnit  
- **Ops:** multi-stage Docker, compose parity, health checks, OpenTelemetry, testing trophy  

</details>

<details>
<summary><b>Full capabilities — Backend pillar</b> (<code>references/backend-spec.md</code>)</summary>

- **OWASP + API Top 10:** all ten pillars with concrete controls  
- **Auth:** HttpOnly sessions, rotating refresh, passkeys — no tokens in `localStorage`  
- **Authorization:** permission RBAC + ABAC/ReBAC/RLS — no hardcoded `role === "admin"`  
- **Concurrency:** 4-layer double-entry defense, idempotency keys, `FOR UPDATE SKIP LOCKED`, outbox  
- **Resilience:** rate limits, cache-aside, DLQ jobs, SIGTERM drain, `/healthz` + `/readyz`  
- **Audit mode:** severity-ranked findings with paths before any refactor  

</details>

<details>
<summary><b>Optional add-ons</b> (loaded only when your answers require them)</summary>

| File | When |
| --- | --- |
| [`ai-product-primer.md`](references/ai-product-primer.md) | Chat, RAG, embeddings, or tool agents |
| [`system-design-in-five-pages.md`](references/system-design-in-five-pages.md) | Not local-only / single-instance; growth or HA |
| [`motion-product-ui.md`](references/motion-product-ui.md) | Logged-in product UI, dashboards, app chrome |

</details>

---

## Customize for your team

Fork and edit `references/*.md` or stage order in `SKILL.md`. Commit the fork to `.agents/skills/project-blueprint/` (or your org’s skills registry) so every developer shares the same standards.

---

<div align="center">

<br>

**Install the skill → prompt once → approve each gate → ship with aligned docs and rules.**

<br>

[Workflow source (`SKILL.md`)](SKILL.md) · [Report issues](https://github.com/calci07/project-blueprint/issues)

</div>