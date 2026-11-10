# DeadBolt: final report (2026-11-02)

## 1. What was built
Native SwiftUI iPhone app (iOS 17+): welcome, level picker (Everyday / Secure / Lockdown), chapters, step screens with Settings path breadcrumbs (no exact-page buttons, by decision), 50 steps in a bundled `steps.json` with per-iOS-version paths, saved progress with undo, passcode and iOS-version checks, iOS-update re-check banner, search, swipe and long-press row actions, Settings with export and delete-all, privacy manifest, draft privacy policy, blue design system. 18 unit tests. All on branch `feat/initial-build` (local).

## 2. Tools actually used
Xcode 27.2, iOS 27.0 simulator only (no 17 or 18 runtime). Impeccable 4.6.0: `impeccable context` and the init flow ran; `/impeccable audit`, `extract`, `polish` were NOT run as commands (audit rubric applied by hand, DESIGN.md and tokens written by hand). Replica, REA, `/goal`, Ralph quickstart: not used (no reference apps; work done interactively). New-app update available for Impeccable (4.8.0) not installed.

## 3. REA findings
None. No reference projects.

## 4. Safeguards (20)
PASS: 7, 8, 9, 11, 20. NOT APPLICABLE: 2, 3, 4, 5, 6, 10, 18. NEEDS REVIEW: 1, 12, 13, 14, 15, 17, 19. BLOCKED: 16. Per-row evidence in `docs/compliance-checklist.md`.

## 5. UX baseline
Missing with reasons: sort/filter remembered (deferred), high contrast (untested), localization (English only). N/A rows each have a reason in `docs/ux-baseline.md`.

## 6. Verification
- `xcodebuild test` on iPhone 18 Pro (iOS 27.0 simulator): 18 tests, 0 failures.
- Release build: succeeded; launched in simulator; no app-level errors found in the log (system noise only).
- Walked welcome, level, chapter, step, Done, undo, search, settings, delete in the simulator; largest Dynamic Type checked.
- Contrast ratios computed by script (see checklist row 14).
- Not run: VoiceOver, haptics, Reduce Motion, Increase Contrast, any real device, performance profiling.

## 7. Differences from the reference
No reference app. Differences from the request: buttons that open the exact Settings page were replaced by breadcrumbs (private API would be rejected); level names changed from Relaxed/Medium/Strict; terracotta studio look replaced by blue at the user's request.

## 8. Blockers and decisions needed
Privacy contact, support URL, hosted privacy policy URL; app icon; device verification of all 50 steps and per-version paths; confirm `latestKnownIOS`; age rating; legal review of policy; "DeadBolt" name clearance (also a 2022 ransomware name); "Secure" level name vs honest-copy rule.

## 9. Status
- **Gate A (engineering work package): met with exceptions.** Features built and tested; UX baseline has no unexplained rows; seven safeguards are NEEDS REVIEW and one BLOCKED.
- **Gate B (ready for release): NOT met.** Unverified Settings paths (a material claim), missing business facts, no app icon, no device testing.

## 10. Deployed or changed externally
Nothing. Nothing pushed; the private GitHub repo exists but holds no commits from this work.
