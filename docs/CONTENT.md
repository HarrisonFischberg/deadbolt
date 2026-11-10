# Deadbolt content: draft step catalog

Human-readable draft of every step. Milestone 1 converts it into `Deadbolt/Resources/Content/steps.json` (schema in the README).

**⚠️ Paths are drafts.** They were written from iOS 17/18-era knowledge. Settings moved into `Settings › Apps › …` in iOS 18, and later releases may move them again. Verify every path on a device running the current iOS before shipping, and fill in `verifiedOn`.

Legend: **L1** Everyday · **L2** Private · **L3** Lockdown · ✅ auto-verifiable · 📴 done off the phone · 🔄 re-check after iOS updates

Situation tags: `travel`, `border`, `protest`, `journalist`, `access` (someone may have access to my phone)

Each tag except `travel` has a **situation guide** in `steps.json` (`situations`): an ordered list of step ids shown from Home, any level. A test fails if a tagged step is missing from its guide. The `access` guide leads with Safety Check, shows a caution first and has no progress bar.

---

## Chapter 1: Lock screen & passcode

| id | Step | Path | Level | Notes |
|---|---|---|---|---|
| `passcode-set` | Use a passcode ✅ | Settings › Face ID & Passcode › Turn Passcode On | L1 | Verify via LocalAuthentication. |
| `passcode-strong` | Use a longer passcode (6+ digits, ideally alphanumeric) | Settings › Face ID & Passcode › Change Passcode › Passcode Options | L1 (alphanumeric = L2) | Can't be verified. Tags: `border`, `protest`. |
| `stolen-device-protection` | Turn on Stolen Device Protection | Settings › Face ID & Passcode › Stolen Device Protection | L1 | iOS 17.3+. Trade-off: 1-hour security delay away from familiar places. 🔄 |
| `auto-lock` | Auto-Lock after 30 seconds–1 minute | Settings › Display & Brightness › Auto-Lock | L1 | |
| `notification-previews` | Show notification previews only when unlocked | Settings › Notifications › Show Previews › When Unlocked | L1 | L3: "Never". |
| `locked-accessories` | Block USB accessories while locked | Settings › Face ID & Passcode › Allow Access When Locked › Accessories (off) | L2 | Blocks forensic tools that connect over the port. Tags: `border`, `protest`. |
| `locked-control-center` | No Control Center while locked | …› Allow Access When Locked › Control Center (off) | L2 | Stops a thief turning on airplane mode. |
| `locked-siri` | No Siri while locked | …› Allow Access When Locked › Siri (off) | L2 | |
| `locked-misc` | Turn off Wallet, Reply with Message, Home Control and Return Missed Calls while locked | …› Allow Access When Locked | L2 | One step, several toggles. |
| `require-attention` | Require Attention for Face ID | Settings › Face ID & Passcode › Require Attention for Face ID | L2 | Face ID won't unlock if eyes are closed. Tags: `protest`, `border`. |
| `erase-data` | Erase data after 10 failed passcode attempts | Settings › Face ID & Passcode › Erase Data | L3 | Trade-off: kids, and you need backups. |
| `biometrics-lockout-move` | Learn the move: disable Face ID in a hurry | Press and hold the side button + either volume button until the sliders appear, then Cancel | L1 | Education step (no toggle). Passcode is then required. Tags: `border`, `protest`. |

## Chapter 2: Updates

| id | Step | Path | Level | Notes |
|---|---|---|---|---|
| `ios-up-to-date` | Be on the latest iOS ✅ | Settings › General › Software Update | L1 | Compare to bundled "latest known"; label it "as of this app version". No network lookup. |
| `auto-updates` | Turn on automatic updates + Security Responses | Settings › General › Software Update › Automatic Updates | L1 | 🔄 |
| `restart-habit` | Restart your phone regularly | (Education) | L2 | A restart clears some non-persistent exploits and returns the phone to the stronger "Before First Unlock" state. Mention iOS's automatic inactivity reboot (18.1+) without overclaiming. |

## Chapter 3: Apple Account

| id | Step | Path | Level | Notes |
|---|---|---|---|---|
| `review-devices` | Remove devices you don't recognize | Settings › [your name] › (device list) | L1 | Tag: `access`. |
| `two-factor` | Confirm two-factor authentication is on | Settings › [your name] › Sign-In & Security | L1 | |
| `recovery-contact` | Set up a Recovery Contact or Recovery Key | Settings › [your name] › Sign-In & Security › Account Recovery | L2 | Required before ADP. |
| `advanced-data-protection` | Turn on Advanced Data Protection | Settings › [your name] › iCloud › Advanced Data Protection | L2 | End-to-end encrypts most iCloud data, including backups. This is the big Fourth Amendment step: Apple can't hand over what it can't read. Trade-off: if you lose all devices *and* recovery, Apple can't help. 🔄 |
| `icloud-web-access` | Turn off iCloud data access on the web | Settings › [your name] › iCloud › Access iCloud Data on the Web | L2 | Only meaningful with ADP on. |
| `security-keys` | Use hardware security keys | Settings › [your name] › Sign-In & Security › Security › Two-Factor Authentication › Verify using › Add Security Key (**verified on iOS 27.2**, 2026-11-09). iOS 17/18 (unverified): Sign-In & Security › Security Keys | L3 | Needs two FIDO keys. 📴 buying them. Tag: `journalist`. |
| `safety-check` | Run Safety Check | Settings › Privacy & Security › Safety Check | L1 | Tag: `access`. Lead step for that situation; warn that changes can be noticed by the other person. |
| `passwords-recommendations` | Fix weak or leaked passwords | Passwords app › Security | L1 | |

## Chapter 4: Network & identity

| id | Step | Path | Level | Notes |
|---|---|---|---|---|
| `private-relay` | Turn on iCloud Private Relay | Settings › [your name] › iCloud › Private Relay | L2 | Requires iCloud+. Explain: hides your IP and browsing from your network and websites; not a full VPN. 🔄 |
| `hide-my-email` | Use Hide My Email for sign-ups | Settings › [your name] › iCloud › Hide My Email | L2 | iCloud+. |
| `mail-privacy` | Protect Mail activity | Settings › Apps › Mail › Privacy Protection | L1 | Blocks tracking pixels. |
| `safari-tracking` | Safari: advanced tracking & fingerprinting protection in all browsing | Settings › Apps › Safari › Advanced › Advanced Tracking and Fingerprinting Protection | L2 | |
| `safari-hide-ip` | Safari: hide IP from trackers and websites | Settings › Apps › Safari › Hide IP Address | L2 | |
| `safari-fraud` | Safari: fraudulent website warning + prevent cross-site tracking | Settings › Apps › Safari | L1 | |
| `wifi-private-address` | Private Wi-Fi address set to Rotating | Settings › Wi-Fi › ⓘ › Private Wi-Fi Address | L2 | Per network. Also "Limit IP Address Tracking" on. |
| `airdrop` | AirDrop: Receiving Off or Contacts Only | Settings › General › AirDrop | L1 | Tag: `protest`. |
| `keyboards-full-access` | Deny "Full Access" to third-party keyboards | Settings › General › Keyboard › Keyboards | L2 | A full-access keyboard can send what you type. |

## Chapter 5: Tracking & ads

| id | Step | Path | Level | Notes |
|---|---|---|---|---|
| `ask-to-track` | Stop apps asking to track you | Settings › Privacy & Security › Tracking › Allow Apps to Request to Track (off) | L1 | |
| `personalized-ads` | Turn off Apple personalized ads | Settings › Privacy & Security › Apple Advertising | L1 | |
| `analytics` | Stop sharing analytics | Settings › Privacy & Security › Analytics & Improvements | L1 | Turn off all toggles. |
| `significant-locations` | Turn off Significant Locations | Settings › Privacy & Security › Location Services › System Services › Significant Locations | L2 | Also consider Routing & Traffic, Improve Maps, iPhone Analytics. Tags: `protest`, `journalist`. |
| `per-app-location` | Location: "While Using" or "Never", and Precise off | Settings › Privacy & Security › Location Services › (each app) | L1 | |
| `app-permissions-review` | Review camera, mic, photos, contacts, Bluetooth, local network | Settings › Privacy & Security › (each) | L2 | |
| `app-privacy-report` | Turn on App Privacy Report and look again in a week | Settings › Privacy & Security › App Privacy Report | L2 | Great "aha" step; schedule a local reminder if notifications are allowed. |
| `paste-permission` | Paste from other apps: Ask | Settings › Apps › (app) › Paste from Other Apps | L3 | |

## Chapter 6: Messages & calls

| id | Step | Path | Level | Notes |
|---|---|---|---|---|
| `contact-key-verification` | Turn on iMessage Contact Key Verification | Settings › [your name] › Contact Key Verification | L3 | Tag: `journalist`. |
| `unknown-senders` | Filter unknown senders; silence unknown callers | Settings › Apps › Messages / Phone | L2 | Reduces phishing. |
| `sms-2fa` | Move account 2FA off SMS where possible | (Education) | L2 | SIM swaps defeat SMS codes. Pairs with the carrier steps. |

## Chapter 7: Off the phone 📴

| id | Step | Where | Level | Notes |
|---|---|---|---|---|
| `carrier-port-lock` | Lock your number against SIM swaps / port-outs | Your carrier's app or account (e.g. number lock / SIM protection / account lock) | L1 | Carrier names change; describe generically, list the major US carriers' feature names as examples, and verify before shipping. |
| `carrier-pin` | Set a carrier account PIN | Carrier account | L1 | |
| `sim-pin` | Set a SIM PIN | Settings › Cellular › SIM PIN | L2 | ⚠️ You need the carrier's default PIN first; too many wrong tries locks the SIM (PUK). Say so loudly. |
| `encrypted-local-backup` | If backing up to a computer, encrypt the backup | Finder › iPhone › "Encrypt local backup" | L2 | |

## Chapter 8: High-risk mode

| id | Step | Path | Level | Notes |
|---|---|---|---|---|
| `lockdown-mode` | Turn on Lockdown Mode | Settings › Privacy & Security › Lockdown Mode | L3 | Explain what breaks (link previews, some web features, attachments, FaceTime from unknown). Tag: `journalist`. |
| `border-prep` | Before crossing a border | (Education) | L3 | Power off before inspection (returns to Before First Unlock), passcode not biometrics, minimize what's on the device. **General information, not legal advice.** Tag: `border`. |
| `protest-prep` | Before a protest | (Education) | L3 | Biometrics off / passcode only, location off, consider a secondary device. Tag: `protest`. |

---

## Rough level counts

- **L1 (Everyday):** ~21 steps
- **L2 (Private):** ~22 more
- **L3 (Lockdown):** ~7 more

Trim during Milestone 1 if Everyday feels long. The goal is that someone can finish it in about 15 minutes.
