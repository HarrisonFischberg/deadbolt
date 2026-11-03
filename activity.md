# Activity log

## 2026-11-02 — scaffold

- Created project skeleton under the `new-app` skill.
- Next: Phase 0 intake and tool-environment verification.

## 2026-11-02 Phase 4 (lean)
- M1 DONE: docs/CONTENT.md -> Deadbolt/Resources/Content/steps.json (50 steps, 8 chapters, verifiedOn null), ContentStore, per-iOS-version paths (pathByMajor, only "Apps" moves so far), ContentValidationTests + NoNetworkTests.
- M2 DONE: ProgressStore (file-backed, excluded from backup), Welcome, level picker, Home, Chapter, Step views, undo toast. 11 tests pass (xcodebuild test, iPhone 18 Pro, iOS 27 sim). Walked welcome > level > chapter > step > Done in the simulator.
- Known gaps: undo restores progress but the view has already advanced; no search; no device checks (M3); instruction 2 repeats the breadcrumb; no accessibility/Dynamic Type pass yet; Impeccable polish/audit not run; nothing committed.
- M3 DONE: DeviceChecks (passcode via LAContext, iOS-version vs bundled latestKnownIOS 27.0, no network), "Checked on this iPhone" badge on verifiable steps, iOS-change banner with Re-check (clears recheckAfterUpdate steps), Undo now returns to the step. 14 tests pass.
- Caveat: the simulator reports a passcode as present (LAContext returns true there), so the "no passcode found" path is covered by unit tests with a fake, not seen on a device. Biometrics check not built (no step uses it). latestKnownIOS "27.0" is a placeholder to confirm. Not committed.
- M4 DONE (simulator evidence only): search on Home (title, why, path; no-results state), checked at standard size in light, and the step screen and chapter list at accessibility-extra-extra-extra-large in dark. Found and fixed: pinned action buttons filled ~40% of the screen at the largest size (now scroll with content), squeezed number badge (ScaledMetric), list icon crowding text, wrapped button labels not centered.
- NOT checked: VoiceOver on a device, Reduce Motion (code uses the environment flag), high contrast, landscape, dark mode of search results and Welcome/Level screens at large sizes, haptics (need a device). Impeccable polish/audit not run.
- M5 DONE (Phase 5/5B, engineering only): Settings (privacy summary, export, delete-all with undo, privacy policy, version, "paths checked on: Not yet"), PrivacyInfo.xcprivacy, bundled policy draft, swipe actions and context menu on step rows, secondary text contrast fix (3.17 -> 6.7+). docs filled: compliance-checklist (20 rows), ux-baseline (37 rows), data-inventory, asset-licenses, claims-evidence, launch-blockers. 18 tests pass.
- Open: UI Undo button after delete-all not seen working in the simulator (toast timed out); unit test passes. No app icon. Nothing from this milestone committed.
- Chapter-complete celebration: "Great work!" pop-up with shield icon, expanding rings and sparks, success haptic, VoiceOver announcement, Reduce Motion respected (static). Fires from HomeView when Completion.newlyCompleted detects a chapter going fully handled (step screen or swipe actions). 20 tests pass. Seen in the simulator after finishing "Updates" (end state only, not the motion frames; haptic needs a device). Not committed.
- Celebration "Continue" now returns to the main list (NavigationStack path + StepRoute). Seen in the simulator finishing "Messages & calls". Removed a stray 📴 from the "Off the phone" chapter title; added a no-emoji test. Not committed.
- Level screen redesign: Everyday (light, lock, "BASICS"), Secure (bold blue gradient, shield, "STRONGER"), Lockdown (dark warning card, orange badge "MOST RESTRICTIVE", warning-triangle lock). Home has a back arrow to the level screen (replaces the sliders sheet); level screen has Back and a note that done steps are kept as a guide, not guaranteed; Home shows a one-time "Kept from before" note after switching. Step screen now says a done mark is the user's own note. Seen in the simulator in light mode only (picker, back flow, carry-over note). Not viewed in dark mode. Not committed.
