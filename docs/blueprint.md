# DeadBolt blueprint (Phase 3)

Basis: README.md (brief), docs/CONTENT.md (step catalog draft), CLAUDE.md (non-negotiables), PRODUCT.md. No reference apps, so no `replica/` input.

## Stack decision
- Native SwiftUI, iPhone, min iOS 17, Apple frameworks only (SwiftUI, LocalAuthentication, optional UserNotifications). Observation via `@Observable` (iOS 17).
- Rejected: web/PWA (cannot read passcode/biometrics, weak haptics); cross-platform (no benefit, bigger privacy surface); any backend (principle: zero network).
- No hosting. Content ships as bundled JSON.

## Hard constraint, applied
No exact-page Settings buttons (decided). Each step shows a breadcrumb `Settings › A › B` plus an "Open Settings" is NOT used as a fake deep link. The one allowed affordance is a plain "Open the Settings app" action via `openSettingsURLString` only if labeled honestly as opening DeadBolt's own page; recommended: omit it and use the app switcher. Decision: omit in v1.

## Levels
Everyday (L1) / Secure (L2) / Lockdown (L3), cumulative. Copy never says the phone "is secure". Steps are filtered by level and by `minIOS <= current iOS`.

## Data model
Content (bundled, read-only), `steps.json` per README schema: chapters[id,title,summary,order]; steps[id (permanent),chapter,title,why,path[],instructions[],tradeoff?,level 1-3,situations[],minIOS,maxIOS?,verify(manual|passcode|biometrics|iosUpToDate),offDevice,recheckAfterUpdate]; `verifiedOn`. `maxIOS` and per-version `pathByMajor` overrides are added so one step can show a different path on iOS 17 vs 18 (the request's "based on your iOS version").
Progress (Codable file in Application Support, keyed by step id): status(done|skipped|notApplicable), date, iosVersionWhenMarked. Plus: chosenLevel, situations[], lastSeenIOSVersion. File protection: complete-until-first-auth. Access: this app only; no sync, no iCloud backup of progress needed (exclude from backup).

## API spec
None. No endpoints, no network.

## Folder structure
As README: App/, Content/, Progress/, Checks/, Features/ (Welcome, LevelPicker, Home, ChapterView, StepView, Recheck), Design/, Resources/ (Content/steps.json, Assets, PrivacyInfo.xcprivacy), DeadboltTests/ (ContentValidation, ProgressStore, NoNetwork).

## State management
Client-only. `ContentStore` (immutable, loaded at launch), `ProgressStore` (@Observable, file-backed, single source of truth), `DeviceChecks` (stateless reads). Restore after relaunch to the last chapter.

## Vendors and data flows
None. No SDKs, analytics, AI, or processors. Data collected: none leaves the device (App Store label: Data Not Collected). Local notifications opt-in, asked in context.

## Feature scoring (0-3: evidence, impact, effort(3=cheap), fit; max 12)
| Feature | E | I | Ef | F | Total | Slice |
| --- | --- | --- | --- | --- | --- | --- |
| Level pick + filtered steps by iOS version | 3 | 3 | 2 | 3 | 11 | 1 |
| Step view: breadcrumb, why, trade-off, Done/Skip/N/A | 3 | 3 | 2 | 3 | 11 | 1 |
| Persisted progress, undo toast, resume | 3 | 3 | 2 | 3 | 11 | 1 |
| Honest welcome (what we can't see) | 3 | 2 | 3 | 3 | 11 | 1 |
| Auto-verify passcode/biometrics/iOS version | 3 | 2 | 2 | 3 | 10 | 1 |
| Search, chapters home, accessibility, dark mode | 2 | 2 | 2 | 3 | 9 | 1 |
| Re-check after iOS update prompt | 2 | 2 | 2 | 3 | 9 | 2 |
| Studio design pass, bolt animation, haptics | 2 | 2 | 1 | 2 | 7 | 2 |
| Situations (travel/border/protest/journalist/access) | 1 | 2 | 1 | 2 | 6 | Later |
| Local re-check notifications | 1 | 1 | 2 | 2 | 6 | Later |
Evidence is thin (no user research); table-stakes only. Careful "someone may have access" path is Later and needs review.

## Milestones (task slot ~40 min each)
1. Xcode project + steps.json from CONTENT.md + ContentValidationTests (+ NoNetworkTests).
2. Welcome, level picker, home, step view, persisted progress, undo.
3. Device checks + iOS-change re-check.
4. Design pass (after design pick), accessibility, empty/error states.
5. Safeguards, privacy manifest, ux-baseline, gates.
Verification: `xcodebuild test` on iPhone simulator (iOS 27 runtime only; iOS 17/18 paths are content-tested, not device-verified).

## Risks / open
- All Settings paths are unverified drafts; per-version paths cannot be device-verified here. App must not ship claiming verification.
- "Secure" level name vs honest-copy rule.
- Name "DeadBolt" (also a 2022 ransomware name): clearance pending.
- Studio icon source `../studio-site/assets/icons/deadbolt.svg` (check it exists).
