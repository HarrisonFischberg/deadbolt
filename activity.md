# Activity log

## 2026-11-02 — scaffold

- Created project skeleton under the `new-app` skill.
- Next: Phase 0 intake and tool-environment verification.

## 2026-11-02 Phase 4 (lean)
- M1 DONE: docs/CONTENT.md -> Deadbolt/Resources/Content/steps.json (50 steps, 8 chapters, verifiedOn null), ContentStore, per-iOS-version paths (pathByMajor, only "Apps" moves so far), ContentValidationTests + NoNetworkTests.
- M2 DONE: ProgressStore (file-backed, excluded from backup), Welcome, level picker, Home, Chapter, Step views, undo toast. 11 tests pass (xcodebuild test, iPhone 18 Pro, iOS 27 sim). Walked welcome > level > chapter > step > Done in the simulator.
- Known gaps: undo restores progress but the view has already advanced; no search; no device checks (M3); instruction 2 repeats the breadcrumb; no accessibility/Dynamic Type pass yet; Impeccable polish/audit not run; nothing committed.
