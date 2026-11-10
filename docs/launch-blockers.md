# Launch blockers

| # | Blocker | Type (missing fact / failed check / legal review / approval) | Owner | Needed for | Status |
| --- | --- | --- | --- | --- | --- |

## Unknown business and legal inputs

Never infer these from a reference app. Never invent them.

- Legal entity and trading name: UNKNOWN
- Business location: UNKNOWN
- Launch countries/states: UNKNOWN
- Public business contact: UNKNOWN
- Privacy contact: UNKNOWN
- Minimum user age / children may use: UNKNOWN
- Pricing, billing, trials, renewal: UNKNOWN
- Refund and cancellation terms: UNKNOWN
- Data types and sensitive data: UNKNOWN
- Vendors, SDKs, analytics, AI providers, processors: UNKNOWN
- Retention or deletion exceptions: UNKNOWN

## Intake (2026-11-02)
- ASSUMED: no sign-in; all data local; offline; no brand/domain/dev-account constraints; no deadline; free on App Store.
- BLOCKER: name "DeadBolt" needs trademark and App Store name availability check before submission.
- RISK: no public API opens arbitrary Settings pages; private `App-Prefs:` URLs risk App Review rejection. Use `UIApplication.openSettingsURLString` and written "Settings > X > Y" paths; blueprint must decide.
- UNKNOWN: legal entity, privacy contact, support URL (needed for App Store listing).
- DECIDED 2026-11-02: breadcrumb paths only; no exact-page Settings buttons (private API, App Store 2.5.1).
- DECIDED 2026-11-02: levels are Everyday, Secure, Lockdown (CLAUDE.md honest-copy rule: never imply "secure" as a guarantee). DECIDED: min iOS 17 (user, 2026-11-02; README said 18).

## Phase 5 (2026-11-02)
- BLOCKED: privacy contact, support URL, hosted privacy policy URL (App Store Connect needs both).
- BLOCKED: app icon (none exists).
- OPEN: verify all 50 steps and per-iOS-version paths on a real device (verifiedOn); iOS 17/18 paths only unit-tested.
- OPEN: confirm latestKnownIOS (placeholder 27.0).
- OPEN: age rating decision; legal review of privacy policy; name clearance for DeadBolt.
- OPEN: VoiceOver, Full Keyboard Access, high contrast, haptics on a device.
- RISK: level named "Secure" vs the honest-copy rule.
