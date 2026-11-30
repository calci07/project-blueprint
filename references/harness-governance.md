# Harness-Style Cross-AI Governance (Stage 4 Reference)

Read this file **once at Stage 4** before writing or updating governance files in the target repo.

## Principles

1. **`AGENTS.md` is a map, not a manual** — target **≤120 lines** for the map sections (docs table, run commands, pointers). Product rules live in `docs/*.md`; do not paste full pillar specs into the map. **Exception:** always append the **Liquid glass** section from this file (implementation cookbook on demand; does not mean every UI must use glass).
2. **One path story** — blueprint specs live under `docs/` (`docs/design.md`, `docs/ARCHITECTURE.md`, `docs/BACKEND.md`) unless the whole repo already uses legacy root paths consistently (then document that single exception here).
3. **Verify before done** — no task is complete until relevant automated checks and (for UI) a user-path check have passed.
4. **Multi-session memory** — `docs/progress.md` is the handoff note between chats; update it when starting and ending substantive work.
5. **Learned rules** — if the same mistake happens twice, encode it in lint/CI, `AGENTS.md`, or the right `docs/*.md` section; do not only explain in chat.
6. **AI products (optional)** — if the app calls LLMs, RAG, or agents, add the short **AI product habits** block below to `AGENTS.md` and put depth in `docs/ARCHITECTURE.md` / `docs/BACKEND.md`. Never paste `references/ai-product-primer.md` into `AGENTS.md`.
7. **Scale & resilience (optional)** — if deploy tier is Cloud growth or HA / traffic spikes, add the short **Scale & resilience habits** block below to `AGENTS.md` and put depth in `docs/ARCHITECTURE.md` / `docs/BACKEND.md`. Never paste `references/system-design-in-five-pages.md` into `AGENTS.md`.

---

## Liquid glass (always append to `AGENTS.md` at Stage 4)

When the user asks for **liquid glass**, **iOS 26 glass**, **Clear Liquid Glass**, **`expo-glass-effect`**, **`<GlassView>`**, or Apple-style frosted floating chrome, follow this section. Replace bracketed placeholders before implementing.

```markdown
## Liquid glass

### Mobile (Expo / React Native)

Apply native iOS 26 Liquid Glass (`expo-glass-effect`) to **[SCREEN / COMPONENT NAME]** on these elements: **[LIST ELEMENTS — e.g. floating header buttons, composer dock, quick actions, segmented control, cards]**.

### Exact Visual Recipe (Clear Liquid Glass Standard)

- **Native iOS 26 (`Platform.OS === 'ios' && isLiquidGlassAvailable()`):**
  - Use `<GlassView>` (`expo-glass-effect`) with:
    - `glassEffectStyle="clear"`
    - `isInteractive={true}` (enables live specular edge shimmer and touch lensing)
    - `colorScheme={isDark ? 'dark' : 'light'}`
    - `tintColor`: Light `rgba(238, 241, 246, 0.34)` | Dark `rgba(26, 32, 48, 0.38)`
    - Subtle hairline border (`borderWidth: StyleSheet.hairlineWidth`, subtle neutral border token — never a dark high-opacity stroke that muddies the native curved specular rim)
  - Group adjacent glass buttons/chips in `<GlassContainer spacing={8–12}>` (`UIGlassContainerEffect`) for unified lighting and morphing.
  - For floating headers/docks, position them absolutely over the scrolling list/content (`paddingTop` / `paddingBottom` on list content) so content passes directly underneath for live behind-the-glass refraction.
- **Primary / Active Tinted Glass (e.g. `+ Add`, active filter chips, primary icon buttons):**
  - Because `UIGlassEffect(style: .clear)` optically blends `tintColor` and washes out foreground contrast, use `glassEffectStyle="regular"`, `tintColor` Light `rgba(11, 13, 18, 0.42)` / Dark `rgba(248, 250, 252, 0.42)`, and a **2pt-inset concentric translucent inner veil** (`pointerEvents="none"`, Light `rgba(11, 13, 18, 0.74)` / Dark `rgba(248, 250, 252, 0.78)`) so live glass lensing stays visible while foreground text/icons achieve WCAG AAA contrast (`>= 8.9:1` Light, `>= 11.5:1` Dark).
  - If an element toggles between default and primary (e.g. filter chips), keep that inner veil `<View>` permanently mounted and toggle its `backgroundColor` to `'transparent'` instead of conditionally mounting/unmounting it inside `<GlassView>`.
- **Non-iOS-26 fallback (`expo-blur` `<BlurView>`):**
  - `intensity={88}`, `tint={isDark ? 'dark' : 'light'}`, translucent overlay Light `rgba(238, 241, 246, 0.40)` / Dark `rgba(26, 32, 48, 0.42)`, and refresh only the leaf `<BlurView>` backdrop on route changes without unmounting children or breaking child flex layout.

### Non-Negotiable iOS 26 Stability Rules (DO NOT VIOLATE)

1. **Zero nested `<GlassView>`s:** Never nest a `<GlassView>` inside another `<GlassView>`. Any icon badge, pill, or `SegmentedControl` sliding thumb inside a glass surface MUST be a plain translucent `<View>` with a subtle hairline border.
2. **Zero Unmounting or Recycled `<GlassView>`s (`expo/expo#51575`):** Never use native `<GlassView>` inside `FlashList`/virtualized recycled rows, transient suggestion chips that unmount on focus/send, or `<BottomSheet>`/`<Modal>` contents that unmount on close. Use calibrated frosted translucent `<View>`s there instead so scrolling, filtering, typing, or closing modals never poisons live sibling glass.
3. **Never Flip Parent Containers Around Glass:** Keep screen scroll wrappers and persistent cards stably mounted (swap inner content instead of toggling `<ScrollView>` vs `<View>` or unmounting an empty card `<GlassView>` to mount a populated one).
4. **Never Clip Native `<GlassView>`:** Never set `overflow: 'hidden'` on `<GlassView>` (`cornerConfiguration` rounds natively; clipping cuts the specular rim and interactive bulge).
5. **Zero Parent `opacity < 1`, `scale`, or Reanimated Wrappers (`expo/expo#41024` & `#51575`):** Never animate `opacity` (`0 → 1` or `< 1`) or `scale` on any ancestor wrapping `<GlassView>` — including root stack transitions, tab scene interpolators, and entrance wrappers. Use plain `<View>` wrappers around glass and pure `translateX` transitions on navigators hosting glass.
6. **Tab Lifecycle (`expo/expo#43732`):** On `<Tabs>`, keep `detachInactiveScreens` enabled and `lazy: true` (so each tab mounts cleanly into a live `UIWindow` on first visit and re-installs `UIGlassEffect` via `didMoveToWindow()` on return), and never remount `<GlassView>` by changing `key` inside `useFocusEffect`.

### Verification Required (mobile)

- Audit **both Light Mode and Dark Mode** contrast (WCAG AA/AAA) for every text label, icon, and active/inactive state.
- Confirm zero nested `<GlassView>`s, zero unmounting/recycled `<GlassView>`s, and run ESLint + `tsc --noEmit`.

### Web

Apply an Apple iOS 26-inspired **Clear Liquid Glass** material system to **[PAGE / COMPONENT NAME]** on these elements: **[LIST ELEMENTS — e.g. floating navbar, bottom dock/composer, header icon buttons, search bar, segmented control, filter chips, bento cards]**.

#### Exact Web Liquid Glass Visual Recipe

Build a single reusable glass primitive/utility (e.g. `<LiquidGlass>` or `.liquid-glass`) supporting **both Light Mode and Dark Mode**:

1. **Clear Liquid Glass Surface (`variant="default"`):**
   - **Backdrop refraction:**
     - `backdrop-filter: blur(22px) saturate(165%) brightness(1.03);`
     - `-webkit-backdrop-filter: blur(22px) saturate(165%) brightness(1.03);`
   - **Calibrated clear tint (never opaque milky white or flat gray):**
     - Light mode (`#F7F8FA` / light canvas): `background: rgba(238, 241, 246, 0.36);`
     - Dark mode (`#080A0F` / dark canvas): `background: rgba(26, 32, 48, 0.40);`
   - **Multi-layer optical specular rim (what makes it look like glass, not a blurry box):**
     - Light mode:
       - `border: 1px solid rgba(255, 255, 255, 0.58);`
       - `box-shadow: inset 0 1px 0.5px rgba(255, 255, 255, 0.82), inset 0 -1px 1px rgba(11, 13, 18, 0.06), 0 8px 24px -8px rgba(11, 13, 18, 0.10), 0 1px 2px rgba(11, 13, 18, 0.05);`
     - Dark mode:
       - `border: 1px solid rgba(248, 250, 252, 0.16);`
       - `box-shadow: inset 0 1px 0.5px rgba(248, 250, 252, 0.24), inset 0 -1px 1px rgba(0, 0, 0, 0.35), 0 10px 28px -8px rgba(0, 0, 0, 0.45);`
   - **Floating-over-content refraction:** Position floating headers, navbars, and docks (`position: fixed` or `sticky`) *over* scrollable content (adding matching `padding-top` / `padding-bottom` to the scroll area) so text and media visibly refract behind the glass as the user scrolls. Pair bottom docks with a subtle edge-only fade mask that never covers behind the glass pill itself.

2. **Primary / Active Tinted Glass (`variant="primary"` — e.g. primary icon CTA, active filter chips):**
   - Never rely on low-opacity tint alone for primary buttons (it washes out foreground text/icons).
   - Keep the outer live glass rim (`backdrop-filter: blur(20px) saturate(160%)`) and layer a **2px-inset concentric high-contrast translucent core** (`pointer-events: none; border-radius: calc(var(--outer-radius) - 2px)`):
     - Light mode core: `rgba(11, 13, 18, 0.78)` with `#FFFFFF` foreground (**>= 9:1 AAA**)
     - Dark mode core: `rgba(248, 250, 252, 0.82)` with `#080A0F` foreground (**>= 11:1 AAA**)

3. **Tactile Interactive Polish (Apple Fluid Physics):**
   - Add a subtle radial specular catch-light on hover (`::before` pseudo-element following pointer `--x`/`--y` or top-edge sheen, `opacity: 0 → 1`, `pointer-events: none`).
   - Instant tactile press feedback (`transform: scale(0.97)` on `:active`, springy release `transition: transform 260ms cubic-bezier(0.22, 1, 0.36, 1)`).
   - Concentric radii rule: any rounded element inside a padded glass container MUST use `innerRadius = outerRadius - padding`.
   - *(Optional progressive enhancement for Chromium)*: subtle SVG edge-refraction displacement filter behind `@supports` while keeping pure `backdrop-filter: blur() saturate()` as the crisp default across Safari, Firefox, and Chrome.

#### Non-Negotiable Web Browser & GPU Rules (DO NOT VIOLATE)

1. **Zero Nested `backdrop-filter`:** Never nest a `backdrop-filter` element inside another `backdrop-filter` element (Safari and Chromium break or flatten nested backdrop sampling). Inner icon badges, tags, and `SegmentedControl` sliding thumbs inside a glass shell MUST use calibrated translucent fills **without** `backdrop-filter`:
   - Inner badge: Light `rgba(11, 13, 18, 0.06)` + `1px solid rgba(11, 13, 18, 0.09)` | Dark `rgba(248, 250, 252, 0.10)` + `1px solid rgba(248, 250, 252, 0.16)`
   - Segmented sliding thumb: Light `rgba(255, 255, 255, 0.90)` | Dark `rgba(248, 250, 252, 0.18)`
2. **Avoid Stacking-Context Traps That Kill `backdrop-filter`:** Never apply `opacity < 1`, `filter`, `clip-path`, or persistent `will-change: transform` on an ancestor wrapping a `backdrop-filter` element (in Safari/WebKit this isolates the backdrop root and stops glass from sampling the page behind it). Animate entrance via `transform` or animate children instead.
3. **No Live `backdrop-filter` on Large Virtualized / High-Velocity Scroll Lists:** Keep live `backdrop-filter` on floating chrome, headers, docks, search bars, segmented tracks, quick actions, and key summary cards. For long/virtualized lists (50+ rows), use matching translucent frosted CSS surfaces (same specular top highlight + hairline border, without `backdrop-filter`) to maintain locked 60/120fps scrolling.
4. **Accessibility & Fallbacks:**
   - Support `@media (prefers-reduced-transparency: reduce)` (increase surface opacity to `0.92+` and drop blur).
   - Support `@media (prefers-reduced-motion: reduce)` (disable scale/pointer sheen motion).
   - Include `@supports not ((backdrop-filter: blur(1px)) or (-webkit-backdrop-filter: blur(1px)))` fallback fill.

#### Verification Required (web)

- Verify **Light Mode and Dark Mode** WCAG AA/AAA contrast on every text label, placeholder, icon, and active/inactive control.
- Confirm zero nested `backdrop-filter` layers, zero stacking-context traps on ancestors, clean responsive behavior across mobile/desktop, and pass lint + typecheck.
```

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

## Scale & resilience habits (add to `AGENTS.md` only when tier is Cloud growth or HA / spikes)

```markdown
## Scale & resilience habits (pointer)

Topology & evolution triggers: `docs/ARCHITECTURE.md` §Scale Horizon. Cache, queues, limits: `docs/BACKEND.md`.

- **Size for peak**, not average; document back-of-envelope req/s before adding infra.
- **Stateless app tier** before a second instance; sessions and uploads never on local container disk.
- **Cache-aside** + TTL **jitter**; delete keys on write; do not cache balances/inventory without a staleness policy.
- **Queues:** idempotent workers, backoff + jitter, DLQ; watch queue depth.
- **Rate limits** on auth and expensive routes; **429** + `Retry-After`; shared counters when multi-instance.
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

- [ ] `AGENTS.md` map sections ≤120 lines; **Liquid glass** appendix appended from this file
- [ ] No duplicated pillar spec text in the map sections
- [ ] `docs/progress.md` exists
- [ ] `CLAUDE.md` is thin pointer only
- [ ] Active `read-*` pillar rules + `session-harness` rules in `.agents/rules/` and `.cursor/rules/`
- [ ] If the product uses LLM/RAG/agents: **AI product habits** section present (pointers only; details in `docs/*.md`)
- [ ] If tier is Cloud growth or HA / spikes: **Scale & resilience habits** section present (pointers only; details in `docs/*.md`)
- [ ] All paths agree with the reconciliation table in `SKILL.md`