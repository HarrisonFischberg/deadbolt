# Compliance checklist — 20 safeguards

Statuses: PASS / FAIL / BLOCKED / NEEDS REVIEW / NOT APPLICABLE.
PASS = engineering checks passed, not legal approval. NOT APPLICABLE needs a
documented reason from actual app behavior. Missing tools or credentials are
BLOCKED, never PASS.

Item text: `~/.claude/skills/new-app/references/safeguards.md`.

| # | Safeguard | Status | Applicability / rationale | Remediation | Files / routes | Tests or checks | Evidence | Owner / open items |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Privacy policy | NEEDS REVIEW | Applies: App Store requires a policy URL and the app should state its data practices. | Drafted from actual behavior (no collection). In-app copy in Settings > Privacy policy. Hosted URL and privacy contact still missing. | Deadbolt/Resources/Legal/privacy-policy.md; Deadbolt/Features/SettingsView.swift | PrivacyTests.testPolicyShipsInBundle; seen in simulator | docs/design/screenshots (Settings) | Owner: privacy contact, hosted URL (studio-site has no deadbolt/privacy page), legal review. |
| 2 | Terms of service | NOT APPLICABLE | Free app, no accounts, no purchases, no user content. Apple's standard EULA applies. | None. |  |  |  | Revisit if paid or accounts are added; legal may still want terms. |
| 3 | Refund policy | NOT APPLICABLE | App is free (intake: free on the App Store); nothing to refund. | None. |  |  |  | Revisit if a price is added. |
| 4 | Cookie policy | NOT APPLICABLE | No web views, cookies, pixels or SDK identifiers. Only a local progress file. | None. | docs/data-inventory.md | NoNetworkTests |  |  |
| 5 | Cookie consent banner | NOT APPLICABLE | No cookies or tracking, so no consent is needed or faked. | None. |  | NoNetworkTests; privacy manifest test |  |  |
| 6 | Form consents | NOT APPLICABLE | No forms. The only text input is an on-device search box. | None. |  |  |  |  |
| 7 | No unnecessary data | PASS | App collects nothing. Local file holds level, step statuses, dates, iOS version; excluded from backup; protected until first unlock. | Privacy manifest declares no tracking and no collected data. | Deadbolt/PrivacyInfo.xcprivacy; Deadbolt/Progress/ProgressStore.swift | PrivacyTests (manifest); NoNetworkTests | docs/data-inventory.md | Engineering PASS only. |
| 8 | Third-party SDK audit | PASS | No third-party packages, SDKs or analytics. Apple frameworks only: SwiftUI, LocalAuthentication. | None needed. | Deadbolt.xcodeproj/project.pbxproj (no package references) | NoNetworkTests bans networking symbols | docs/data-inventory.md |  |
| 9 | No dark patterns | PASS | Reviewed welcome, level picker, step answers, delete flow: no upsell, no forced consent, no guilt copy, delete is one tap with undo. | None. | Deadbolt/Features/* | Manual review; simulator walkthrough | screenshots | Owner review of copy recommended. |
| 10 | No hidden fees | NOT APPLICABLE | Free app, no purchases. | None. |  |  |  | Revisit if paid. |
| 11 | No fake reviews | PASS | No reviews, ratings, testimonials or user counts anywhere in the app. | None. | docs/claims-evidence.md | grep of app copy |  |  |
| 12 | No unsupported claims | NEEDS REVIEW | Copy scanned for 'unhackable', 'guarantee', 'certified', 'compliant': none. But every Settings path and the advice itself are unverified drafts (verifiedOn is empty) and the app shows 'Not yet' for that. | Verify each step on a device on the current iOS; keep the Not yet label until then. | Deadbolt/Resources/Content/steps.json | grep; ContentValidationTests | docs/claims-evidence.md | Owner/device verification pass required before release. |
| 13 | Accessibility alt text | NEEDS REVIEW | Decorative SF Symbols are hidden from VoiceOver; icon-only buttons (change level, settings, next/previous step) have labels; breadcrumbs read as 'In Settings: ...'. VoiceOver itself not tested. Final pass added header traits, announcements and focus handling. | Run VoiceOver on a device. | Deadbolt/Design/Components.swift; Deadbolt/Features/* | Code review |  | Needs device VoiceOver test. |
| 14 | Color contrast | NEEDS REVIEW | Computed: white on accent fill 5.64, accent on paper 5.20, accent-light on navy 7.79. Found system secondary grey was 3.17 on paper and replaced it (6.7+ light, 7.7+ dark). Rendered screens checked by eye in light and dark only. | Added DB.textSecondary. | Deadbolt/Design/Theme.swift | Python contrast calc (this milestone) | simulator screenshots | High-contrast mode and tinted states not tested. |
| 15 | Keyboard navigation | NEEDS REVIEW | Native controls and system search; Full Keyboard Access and focus order not tested on a device or simulator. | Test with a hardware keyboard. |  |  |  | Needs manual test. |
| 16 | Business details | BLOCKED | App Store needs a support URL and privacy contact. None supplied; not invented. | Owner to provide. |  |  |  | Owner: legal/trading name, support URL, privacy contact. |
| 17 | Children's data | NEEDS REVIEW | App collects no personal data from anyone. Audience is general; age rating answers are an owner decision (min age not set at intake). | Owner picks age rating. |  |  |  | Owner decision. |
| 18 | Email unsubscribe | NOT APPLICABLE | App sends no email and has no email address field. | None. |  |  |  |  |
| 19 | Asset and code licenses | NEEDS REVIEW | Only SF Symbols and system fonts (Apple, allowed in apps on Apple platforms). No third-party code. No app icon yet. | App icon must be created. | docs/asset-licenses.md |  |  | Owner: app icon. |
| 20 | Data deletion request | PASS | Settings > Delete all my data removes level and progress, returns to the welcome screen, and offers Undo for 6 seconds. Export is also available. | None. | Deadbolt/Features/SettingsView.swift; ProgressStore.reset/undoReset | PrivacyTests.testDeleteAndUndo; simulator: delete shown, Welcome appeared | simulator screenshots | UI Undo button not observed working (toast had expired); covered by unit test. |
