# Design directions (Phase 3B, lean: 3 concepts, no per-concept critique)

Core flow: pick a level, then one step screen (why, breadcrumb path, instructions, trade-off, Done/Skip/Doesn't apply). Same mock data in all three (`Deadbolt/Shared`). Branches `ui-1`..`ui-3` in `../deadbolt-ui-N`, local only.

1. **Strike Plate** (ui-1): studio look. Warm paper, terracotta, heavy tight grotesk, mono labels, stacked level cards, a bolt-style progress bar. For people who want it to feel like a crafted, friendly product.
2. **Native Ledger** (ui-2): stock iOS. Grouped lists, segmented level control, large title, one terracotta tint. Reads as a Settings companion. For people who want it to feel trustworthy and familiar.
3. **Vault Dial** (ui-3): dark-first and tactile. A tumbler picks the level, mono breadcrumb tree, swipe-through steps, glow. For people who want it to feel like a vault.

Screenshots (iPhone 18 Pro simulator, iOS 27, light and dark): `docs/design/screenshots/c{1,2,3}-{picker,step}-{light,dark}.png`. Captured with `xcrun simctl io` in the Simulator. Impeccable critique/audit not run on concepts (lean mode); it runs once on the approved one.
