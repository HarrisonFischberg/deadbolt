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
- Design (decided 2026-11-08): **Vault Indigo** is the default theme (main #2E4BA8, accent #A8352E, supporting #535E83). The 2026-11-02 iPhone-like blue stays as the **Classic Blue** option in Settings. Appearance is Match System (default) / Light / Dark. Both themes: bold type, mono labels, shield-lock icon, springy motion, haptics. Tokens in `Deadbolt/Design/Theme.swift`, rules in `DESIGN.md`. Respect Reduce Motion and Dynamic Type.
