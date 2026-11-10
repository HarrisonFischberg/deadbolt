# Deadbolt

**Lock down your iPhone, one setting at a time.**

Deadbolt is an iOS app that walks a person through tightening their iPhone's security and privacy settings: Stolen Device Protection, Advanced Data Protection, iCloud Private Relay, tracking, lock-screen exposure, and the things off the phone that matter just as much (like a carrier port-out PIN against SIM swaps). It explains *why* each setting matters in plain language, shows the exact path in Settings, and lets the user tick it off.

It is app **No. 002** from the same independent studio as [Keepsake](../keepsake) (studio name still undecided; the website mock-up in `../studio-site` uses the placeholder "Nameless").

> **Status:** First build is in (SwiftUI, iOS 17+, 50 bundled steps, saved progress, 18 unit tests). Not release-ready: see [`docs/final-report.md`](docs/final-report.md) and [`docs/launch-blockers.md`](docs/launch-blockers.md). If you are an agent picking this up, read this file, then [`docs/CONTENT.md`](docs/CONTENT.md), then [`CLAUDE.md`](CLAUDE.md).

---

## Why this exists

- iOS is private by default in places, and wide open in others. The good settings are scattered across a dozen screens, change location between releases, and some reset after updates.
- Apple's built-in **Safety Check** only covers who can see your sharing and access. **iVerify**-style apps scan for compromise. Nothing gives you an opinionated, friendly, step-by-step guide to tightening *everything*.
- The studio's values: privacy, anti-surveillance, pro-Fourth-Amendment, simplicity, minimalism. Deadbolt is those values as a product.

## The hard constraint (read this first)

**iOS apps cannot read or change system settings.** The sandbox forbids it, and deep links into specific Settings screens (`prefs:root=…`, `App-prefs:…`) are private API. Apps that use them are rejected under App Store guideline 2.5.1.

So Deadbolt is **a guided walkthrough, not a scanner.** Be honest about this in the UI ("iOS doesn't let apps see your settings, so Deadbolt doesn't pretend to"). That honesty is part of the brand.

What the app **can** verify on-device:

| Check | API |
| --- | --- |
| A passcode is set | `LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error:)` |
| Face ID / Touch ID is enrolled | `LAContext().canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error:)` + `biometryType` |
| iOS version | `UIDevice.current.systemVersion` / `ProcessInfo.processInfo.operatingSystemVersion` |
| iOS changed since last visit | Compare the stored version with the current one, then prompt a re-check |

The only Settings link allowed is `UIApplication.openSettingsURLString`, which opens **Deadbolt's own** settings page, not the target screen. Do not use it as a fake "take me there" button. Show the path as a breadcrumb instead.

Everything else is **self-reported**: the user flips the switch and taps **Done**, **Skip**, or **Doesn't apply**.

## Product principles

1. **Zero network code.** No analytics, no crash reporting SDKs, no remote config, no content downloads. All content ships in the app bundle and updates with app updates. A privacy app that phones home is a joke. CI enforces this (see [Guardrails](#guardrails)).
2. **No account, no sign-in, no tracking.** The App Store privacy label must be **"Data Not Collected."**
3. **Honest, never alarmist.** Explain the trade-off for every setting ("Erase after 10 failed attempts: great against thieves, bad if you have a toddler"). Never say "secure" or "unhackable"; say "hardened" or "tightened". No fake "security score". Progress means how many steps are done, not how safe you are.
4. **One thing at a time.** One setting per screen. No menus, no clutter.
5. **Built like a game, runs like a tool.** Satisfying haptics, a bolt that slides shut when you finish a chapter, glossy 3D icon style. Match the studio look (see [Design](#design)).
6. **Not legal advice.** Border, protest and journalist guidance is general information; say so once, clearly.

## Core experience

1. **Welcome** → one screen explaining what Deadbolt can and can't do.
2. **Choose a level:**
   - **Everyday:** the settings everyone should have (≈20 steps, ~15 minutes).
   - **Private:** plus tracking, network and account hardening (≈40 steps).
   - **Lockdown:** plus everything for high-risk people (Lockdown Mode, security keys, Contact Key Verification).
3. **Optionally choose situations** that add or highlight steps: *Traveling*, *Crossing a border*, *Going to a protest*, *Journalist / source protection*, *Someone may have access to my phone*.
   - ⚠️ The last one (intimate-partner / stalking situations) needs care. Changing settings can alert an abuser. Lead with Apple's **Safety Check** and the note about risk, and link to Apple's *Personal Safety User Guide*. Don't gamify this path.
4. **Chapters → steps.** Each step shows:
   - Title + one-sentence *why*
   - The Settings path as a breadcrumb (`Settings › Face ID & Passcode › Stolen Device Protection`)
   - Short numbered instructions
   - Trade-off / caveat (if any)
   - Buttons: **Done** · **Skip** · **Doesn't apply**
   - Auto-verified steps show a live ✓ from the device check instead of a Done button.
5. **Chapter complete** → the bolt animation plus a haptic.
6. **After an iOS update** (detected at launch): "iOS changed from 18.4 to 18.5. Settings sometimes move or reset. Re-check 6 steps?" Optionally schedule a **local** notification (UNUserNotificationCenter, no push, no server) to re-check periodically. Notifications are opt-in.
7. **Home** → chapters with progress, level switcher, "Re-check everything".

## Content

The step catalog lives in [`docs/CONTENT.md`](docs/CONTENT.md) as a human-readable draft. Milestone 1 converts it into bundled JSON.

**Settings paths drift every iOS release.** The draft was written from iOS 17/18-era knowledge. Before shipping, **verify every path on a real device running the current iOS release**, and record the version it was verified against (`verifiedOn` in the schema).

### Content schema (`Deadbolt/Resources/Content/steps.json`)

```jsonc
{
  "contentVersion": 1,
  "verifiedOn": "18.5",              // iOS version the paths were last checked against
  "chapters": [
    { "id": "lock-screen", "title": "Lock screen", "summary": "…", "order": 1 }
  ],
  "steps": [
    {
      "id": "stolen-device-protection",     // stable forever; progress is keyed on it
      "chapter": "lock-screen",
      "title": "Turn on Stolen Device Protection",
      "why": "Someone who watched you type your passcode still can't change your Apple Account or see your passwords without Face ID.",
      "path": ["Settings", "Face ID & Passcode", "Stolen Device Protection"],
      "instructions": ["Scroll down and tap Stolen Device Protection.", "Turn it on."],
      "tradeoff": "Some changes take an hour's delay when you're away from familiar places.",
      "level": 1,                            // 1 Everyday, 2 Private, 3 Lockdown
      "situations": ["travel", "protest"],   // optional emphasis tags
      "minIOS": "17.3",                      // hide on older iOS
      "verify": "manual",                    // "manual" | "passcode" | "biometrics" | "iosUpToDate"
      "offDevice": false,                    // true for carrier / account steps done elsewhere
      "recheckAfterUpdate": false
    }
  ]
}
```

Validate the file in a unit test: unique IDs, every `chapter` exists, `level` ∈ 1…3, non-empty `path`/`instructions`, and `minIOS` parses.

## Architecture

- **Swift + SwiftUI**, Xcode (latest stable). **Minimum iOS 18** unless there's a reason to go lower.
- **No third-party dependencies.** Apple frameworks only: SwiftUI, LocalAuthentication, UserNotifications (optional), and StoreKit only if we choose in-app purchase.
- **Persistence:** progress is a small `Codable` struct saved to a JSON file in Application Support (or `UserDefaults`), keyed by step `id`, with the status, the date, and the iOS version when it was marked. Nothing syncs, not even CloudKit. There's no reason for this data to leave the phone.
- **Suggested layout:**

  ```
  Deadbolt.xcodeproj
  Deadbolt/
    App/            DeadboltApp.swift, RootView
    Content/        Models (Chapter, Step), ContentStore (loads bundled JSON)
    Progress/       ProgressStore (Codable, file-backed), iOS-version change detection
    Checks/         DeviceChecks (LocalAuthentication, OS version)
    Features/       Welcome, LevelPicker, Home, ChapterView, StepView, Recheck
    Design/         Colors, Typography, BoltAnimation, Haptics
    Resources/      Content/steps.json, Assets.xcassets, PrivacyInfo.xcprivacy
  DeadboltTests/    ContentValidationTests, ProgressStoreTests, NoNetworkTests
  ```

- **Privacy manifest (`PrivacyInfo.xcprivacy`)** is required. Declare `NSPrivacyTracking = false`, no tracking domains, no collected data types. Declare required-reason APIs actually used (e.g. `UserDefaults` → reason `CA92.1`).
- **Accessibility:** Dynamic Type, VoiceOver labels on every control (breadcrumbs read as "Settings, then Face ID & Passcode, then…"), Reduce Motion disables the bolt animation, sufficient contrast.

## Guardrails

- **No-network check** (script + CI, and a unit test that greps the source): fail the build if Swift sources reference `URLSession`, `URLRequest`, `NWConnection`, `import Network`, `WKWebView`, `SFSafariViewController`, or any `http(s)://` string other than an allowlist of Apple help-page links opened via `openURL` (those open in Safari, outside the app).
- **No private API:** fail on `prefs:` / `App-prefs:` strings.
- **Content validation test** as described above.

## Design

Match the studio website (`../studio-site`, modeled on notbor.ing):

- **Palette:** clay/terracotta primary (icon gradient `#e3957a → #c4664a → #94442f`), warm paper background `#faf8f4`, ink `#1c1b19`, cream `#fffaf3`.
- **Type:** bold, tight grotesk headings (system SF Pro, heavy, negative tracking); monospaced uppercase labels for step numbers ("STEP 04 / 12").
- **Icon:** glossy 3D keyhole on a terracotta tile. Source SVG: `../studio-site/assets/icons/deadbolt.svg`.
- **Feel:** soft layered shadows, springy transitions, `.sensoryFeedback` haptics on Done, a deadbolt that visibly slides into the strike plate when a chapter completes.

## Business

- Undecided. The leading option is a **paid-upfront, one-time purchase** (no StoreKit code, no subscriptions). Content updates for each iOS release are the ongoing value.
- **Maintenance reality:** every iOS release moves settings. Budget a content pass each September (and for x.1–x.4 releases).
- **Name:** "Deadbolt" isn't trademark-checked yet. Heads-up: *DeadBolt* was also the name of a 2022 ransomware strain that hit QNAP NAS devices. Check App Store name availability early.

## Milestones

1. **Content → JSON.** Convert `docs/CONTENT.md` into `steps.json` + `ContentValidationTests`. Create the Xcode project with the layout above.
2. **Skeleton flow.** Welcome → Level picker → Home (chapters) → Step view with Done/Skip/Doesn't apply → persisted progress.
3. **Device checks.** Passcode, biometrics, iOS-version-change re-check prompt.
4. **Design pass.** Studio look, bolt animation, haptics, Reduce Motion, Dynamic Type.
5. **Situations.** Border / protest / travel / journalist emphasis; the careful "someone may have access" path. *Situation guides on Home (border, protest, protecting sources, someone may have access) landed 2026-11-08; travel has no tagged steps yet.*
6. **Guardrails + privacy manifest + App Store prep.** No-network CI, privacy label "Data Not Collected", screenshots, copy.
7. **Verification pass.** Walk every step on a device running the current iOS and update `verifiedOn`.

## Related

- Studio website mock-up: `../studio-site` (Deadbolt page: `apps/deadbolt/`)
- Sibling app: `../keepsake` (Chrome extension; iOS version + CloudKit sync planned)
