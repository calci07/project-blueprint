# Agent instructions (snippet)

Append the **Liquid glass** section below to your app’s root `AGENTS.md` so agents implement frosted UI correctly. Full blueprint runs append this automatically at Stage 4 (`references/harness-governance.md`).

When the user asks for liquid glass, iOS 26 glass, `expo-glass-effect`, or `<GlassView>`, follow this section. Replace bracketed placeholders before implementing.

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
- **Non-iOS-26 Fallback (`expo-blur` `<BlurView>`):**
  - `intensity={88}`, `tint={isDark ? 'dark' : 'light'}`, translucent overlay Light `rgba(238, 241, 246, 0.40)` / Dark `rgba(26, 32, 48, 0.42)`, and refresh only the leaf `<BlurView>` backdrop on route changes without unmounting children or breaking child flex layout.

### Non-Negotiable iOS 26 Stability Rules (DO NOT VIOLATE)

1. **Zero Nested `<GlassView>`s:** Never nest a `<GlassView>` inside another `<GlassView>`. Any icon badge, pill, or `SegmentedControl` sliding thumb inside a glass surface MUST be a plain translucent `<View>` with a subtle hairline border.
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