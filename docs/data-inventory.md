# Data inventory

| Data collected | Purpose | Collection point | Recipient / storage | Retention | Deletion mechanism |
| --- | --- | --- | --- | --- | --- |
| Chosen level | Remember the user's choice | Level picker | progress.json in Application Support on device only | Until deleted | Settings > Delete all my data, or delete the app |
| Step statuses with date and iOS version | Show progress, offer re-check after iOS updates | Step screen, swipe actions | Same file | Until deleted | Same |
| Last seen iOS version | Detect iOS updates | Home | Same file | Until deleted | Same |
| Appearance choice (Match System, Light or Dark) | Show the look the user picked | Settings | UserDefaults on device only | Until the app is deleted | Pick another option, or delete the app |
| Passcode present (boolean), iOS version | Live check on two steps | LocalAuthentication, UIDevice | Memory only, never saved or sent | None | n/a |

No vendors, SDKs, analytics, accounts or network calls. File is excluded from backup and uses file protection until first unlock. Export is user-initiated through the share sheet.
