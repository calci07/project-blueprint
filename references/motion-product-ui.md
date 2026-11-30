# Product UI motion (SaaS / app chrome)

Load this appendix in **Stage 1** when the product includes logged-in dashboards, settings, dense forms, or application chrome. **Skip** for marketing-only sites (heroes, Lenis, scroll-trigger motion stay governed by the main motion section in `design-spec.md`).

Copy the rules below into `docs/design.md` under a **Product UI motion** heading when in scope.

1. **Frequency:** Do not animate high-frequency actions; keep keyboard-driven and shortcut paths instant (no transition delay).
2. **Purpose:** Motion must give feedback, spatial context, or state change—no decorative-only animation in app UI.
3. **Easing:** No `ease-in` on enter/exit; use `ease-out`. Use `ease-in-out` only when on-screen elements change position.
4. **Curves:** Prefer strong custom curves (e.g. `cubic-bezier(0.23, 1, 0.32, 1)`) over weak defaults.
5. **Duration:** Cap routine UI motion at 300ms; buttons 100–160ms, tooltips 125–200ms, menus 150–250ms.
6. **Scale:** Never animate from `scale(0)`; open from ~0.95. Use ~0.97 scale on `:active` for press feedback.
7. **Origin:** Scale popovers from their trigger (`transform-origin`); keep modals centered.
8. **Interruptibility:** Use CSS transitions or springs on sheets, drawers, and dismissible panels—not one-shot keyframes—so Escape and reverse gestures mid-flight feel natural.
9. **GPU:** Animate `transform` and `opacity` only; avoid layout properties and per-frame parent CSS variable updates during drag.
10. **Hover:** Gate hover-only effects with `@media (hover: hover) and (pointer: fine)`.
11. **Reduced motion:** When `prefers-reduced-motion` is on, remove or shorten travel; keep opacity/state fades so feedback stays clear.
12. **Tooltips:** Delay the first tooltip to prevent accidents; once active, adjacent tooltips may open with no extra delay.
13. **Defaults:** Ship sharp easing and timing as component/library defaults—most users never open settings.
14. **Verify:** Review app-chrome motion at 2–5× slow motion in DevTools before shipping.

**Inspiration (patterns, not dependencies):** product-craft motion guidance (e.g. Emil Kowalski / Icons on Craft)—snappy native-feeling UI over decorative motion.