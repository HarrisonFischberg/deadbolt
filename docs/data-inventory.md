# Data inventory

| Data collected | Purpose | Collection point | Recipient / storage | Retention | Deletion mechanism |
| --- | --- | --- | --- | --- | --- |
| Chosen level | Remember the user's choice | Level picker | progress.json in Application Support on device only | Until deleted | Settings > Delete all my data, or delete the app |
| Step statuses with date and iOS version | Show progress, offer re-check after iOS updates | Step screen, swipe actions | Same file | Until deleted | Same |
| Last seen iOS version | Detect iOS updates | Home | Same file | Until deleted | Same |
| Appearance choice (Match System, Light or Dark) | Show the look the user picked | Settings | UserDefaults on device only | Until the app is deleted | Pick another option, or delete the app |
| Passcode present (boolean), iOS version | Live check on two steps | LocalAuthentication, UIDevice | Memory only, never saved or sent | None | n/a |
| Send Debug Logs (2026-11-08): the note typed under "What went wrong?", app version and build, iPhone model, iOS version, language, and the error and fault lines the system logged for this launch (Apple frameworks included; private values stay redacted as `<private>`) | Let the user report a problem to support | Settings > "Send Debug Logs to support@rarecreatures.app" | A draft in the user's own email app, addressed to support@rarecreatures.app, which the user can read and edit and which is sent only if they tap Send there (copied to the clipboard instead if no email app opens). The app itself sends nothing. While typed, the note is kept in UserDefaults (`supportDraft`) | Note: until the draft opens. Email: in the owner's mailbox until deleted | Clear the field; ask support to delete the email |

No vendors, SDKs, analytics, accounts or network calls. Send Debug Logs only opens a draft in the user's email app. File is excluded from backup and uses file protection until first unlock. Export is user-initiated through the share sheet.
