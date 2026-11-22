# Releasing DeadBolt

```sh
./release.sh                                         # dry run: archive, upload nothing
./release.sh --live                                  # next build number, archive, upload to TestFlight
./release.sh --track production                      # dry run of the App Store path (blocker check, listing check, archive)
./release.sh --live --track production --version 1.0 # archive, upload, push store/ios, submit for review (automatic release)
```

DeadBolt 1.1 is live on the App Store as "Deadbolt: Phone Lockdown" (app id 6834534258, bundle ID
`app.rarecreatures.deadbolt`). The listing lives in `store/ios/` (deliver layout). Before a production run:

- `--track production` refuses while `docs/launch-blockers.md` has any `- BLOCKER:`, `- BLOCKED:`
  or `- OPEN:` line. To clear one, rewrite the line as `- DECIDED <date>:` or
  `- RESOLVED <date>:`; never delete it.

## Environment variables

| Variable | What it is |
| --- | --- |
| `ASC_KEY_ID` | App Store Connect API key ID (team key, already in `~/.zshrc`) |
| `ASC_ISSUER_ID` | Issuer ID shown above the keys list |
| `ASC_KEY_PATH` | Path to `AuthKey_<id>.p8`, kept outside the repo |

Signing: the archive uses the Apple Development identity, and the export through
`Config/ExportOptions-AppStore.plist` with `-allowProvisioningUpdates` and the API key gets
Apple's cloud-managed distribution certificate. No local distribution certificate is needed.
The build number is one above the higher of the project's and the latest TestFlight build.

## Steps that can't be automated

App Store Connect app record and name, App Privacy ("Data Not Collected"), price (undecided:
see README "Business") and availability, age rating answers, agreements and EU trader status,
and the review phone number.
