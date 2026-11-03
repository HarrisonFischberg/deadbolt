# Product

<!-- impeccable:product-schema 1 -->

## Platform

ios

## Stack

Native SwiftUI, iPhone only. No backend, no AI features.

## Users

Everyday iPhone owners who want a safer phone, and privacy-minded power users who want a complete checklist. Both sit down once, for a focused session, to work through their settings. (User answered "both" of the everyday-owner and power-user options.)

## Product Purpose

DeadBolt helps someone set their iPhone's security and privacy settings to a level they choose. They pick a level (Everyday, Secure, Lockdown), and the app walks them through only the settings that apply to their iOS version, with step-by-step instructions. Success: a user finishes a walkthrough and knows which settings to change and why.

## Positioning

One level choice generates a version-aware walkthrough: only the steps that exist on the user's iOS version, each showing the exact Settings path as a breadcrumb (iOS has no public deep link to it). A generic checklist cannot adapt to both the chosen level and the installed iOS version.

## Operating Context

Used on the iPhone being secured, switching back and forth between DeadBolt and the Settings app. Works offline.

## Capabilities and Constraints

- Three levels, decided 2026-11-02: Everyday, Secure, Lockdown (replaces Everyday/Private/Lockdown in README.md and Relaxed/Medium/Strict in the request). Note CLAUDE.md bans calling the phone "secure"; the level name must not imply a guarantee. Existing brief: README.md and docs/CONTENT.md.
- Progress is self-reported. iOS exposes no way to read or write most settings, so the app never claims a setting has been changed or verified.
- No data leaves the device: no accounts, analytics or network use.
- No button can open the exact Settings page: the only public link, `UIApplication.openSettingsURLString`, opens DeadBolt's own page, and `prefs:`/`App-prefs:` URLs are private API (App Store 2.5.1). Show the path as a breadcrumb instead. Decided 2026-11-02: breadcrumbs, no exact-page buttons (user confirmed, overriding the original request).
- Accessibility is required: VoiceOver, Dynamic Type and Reduce Motion on every screen.
- Undecided: legal entity, privacy contact, support URL, final name clearance for "DeadBolt".

## Brand Commitments

Name: DeadBolt (working name, trademark and App Store clearance pending). Look decided by the user 2026-11-02: iPhone-like white and blue in light mode, navy and blue in dark mode (replaces the studio terracotta look). No domain.

## Evidence on Hand

None. No reviews, testimonials, benchmarks or user research. Do not fabricate any.

## Product Principles

1. Honest about limits: never imply the app can see or change a setting.
2. The user's chosen level sets the pace: no step appears that the level does not call for.
3. Every step explains what it does and what it costs the user.
4. Private by construction: nothing leaves the phone.
5. Accessible by default, not as an add-on.

## Accessibility & Inclusion

VoiceOver, Dynamic Type and Reduce Motion supported on every screen; 44pt minimum targets; every gesture has a visible alternative.
