# Deadbolt: notes for agents

Start with `README.md` (the product brief, architecture and milestones), then `docs/CONTENT.md` (the step catalog). Work milestone by milestone; tick them off in the README as they land.

Non-negotiables:

- **No network code, ever.** No URLSession, Network framework, WebKit, analytics, crash SDKs or remote config. Content ships in the bundle.
- **No third-party dependencies.** Apple frameworks only.
- **No private API.** Never use `prefs:` / `App-prefs:` URLs. The only Settings link allowed is `UIApplication.openSettingsURLString` (Deadbolt's own page).
- **Don't claim to detect what iOS won't let us see.** Only passcode, biometrics and iOS version are verifiable; everything else is self-reported.
- **Honest copy:** "hardened"/"tightened", never "secure"/"unhackable"; state trade-offs; border/protest guidance is "not legal advice".
- Step `id`s are permanent (saved progress is keyed on them). Don't rename them.
- Settings paths in `docs/CONTENT.md` are unverified drafts. Mark anything you verify with the iOS version you checked it on.
- Design (decided 2026-11-08): **Vault Indigo** is the only theme (main #2E4BA8, accent #A8352E, supporting #535E83); Classic Blue was removed 2026-11-09. Appearance is Match System (default) / Light / Dark. Layout is **Keyhole** (decided 2026-11-10): indigo header over a paper sheet, the icon's shield as the progress gauge, one filled button per screen. Bold type, mono labels, springy motion, haptics. Tokens in `Deadbolt/Design/Theme.swift`, rules in `DESIGN.md`. The shield only ever counts steps the user marked; never caption it as protected or safe. Respect Reduce Motion and Dynamic Type.

## Releasing to the App Store

DeadBolt has never shipped and is not release-ready (`docs/launch-blockers.md`). When Harold
says DeadBolt is good for release ("push it to Apple", "ship it", "release it"), that message is
his approval for the whole release, but check the blockers first:

1. Merge the open PRs he named into feat/initial-build (only the ones he named), and work in a fresh worktree off origin/feat/initial-build.
2. Run `zsh -ic 'cd <worktree> && ./release.sh --track production'` (dry run). It refuses while
   `docs/launch-blockers.md` has a `- BLOCKER:`, `- BLOCKED:` or `- OPEN:` line, while there is no
   App Store Connect record, and while `store/ios/` is missing. If it refuses, stop and tell him
   the open items in a short list, with what he has to decide for each. Don't mark any item
   resolved yourself unless he says it is.
3. Once it passes: pick the version (1.0 first, then minor for features, patch for fixes). From the
   second version on, write `store/ios/metadata/en-US/release_notes.txt` from the PRs merged
   since the last version.
4. Check `docs/data-inventory.md` and the published privacy policy: the label must stay "Data Not
   Collected". If a change adds a data flow, stop and tell him.
5. `zsh -ic 'cd <worktree> && ./release.sh --live --track production --version X.Y'` archives,
   uploads, pushes `store/ios/` and submits for review with automatic release.
6. Commit the version and notes, open a PR and merge it. Tell him one line: the version, the build
   number, and that it's waiting for review.

TestFlight only, once the App Store Connect record exists: `./release.sh --live`.
