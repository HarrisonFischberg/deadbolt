# Native audit, full app (2026-11-02)

Method: read-through of all Swift sources against `audit.native.md` and `ios.md`, plus the simulator checks from earlier milestones. The `/impeccable audit` command itself was NOT run as a command; the rubric was applied by hand. No profiling, no VoiceOver on a device.

| # | Dimension | Score | Key finding |
|---|---|---|---|
| 1 | Accessibility | 3 | Labels, 44pt targets, Dynamic Type and contrast are handled. Fixed in this pass: headings, toast announcements, focus after step change. Not tested with VoiceOver. |
| 2 | Performance | 3 | Small bundled data, lists lazy. Nothing measured. |
| 3 | Appearance & theming | 3 | Tokens with light and dark; no response to Increase Contrast. |
| 4 | Platform conformance | 3 | NavigationStack, sheets, system List in Settings. Home chapters and level choices are bespoke cards (ios.md prefers grouped lists). |
| 5 | Adaptivity | 2 | iPhone portrait only; fine for scope, untested in landscape. |
| **Total** | | **14/20** | Good |

**Platform verdict:** reads as a native iPhone app. Custom button style and card stacks are the brand layer the user approved; they are the main departure.

## Findings
- P1 (fixed): headings had no header trait; undo toasts were silent to VoiceOver; focus did not move after Done. Now: header traits, announcements, `AccessibilityFocusState`.
- P2 (fixed): the change-level sheet had no Cancel.
- P2 (open): Increase Contrast not honored by custom colors.
- P2 (open): `withAnimation` in the two toasts ignores Reduce Motion.
- P2 (open): Home chapter cards and level cards are bespoke, not grouped lists. Product decision, left as is.
- P3 (open): `steps(level:ios:)` recomputed several times per render; fine at 50 steps.
- P3 (open): exported progress file stays in the temp folder until iOS clears it.
- P3 (open): landscape and iPad unsupported by design.

## Positive
Tokens in one file, every control labeled, strict no-network guard test, honest copy, undo instead of confirm dialogs.
