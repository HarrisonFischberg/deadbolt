# Releasing DeadBolt

```sh
./release.sh                                         # dry run: archive, upload nothing
./release.sh --live                                  # next build number, archive, upload to TestFlight
./release.sh --track production                      # dry run of the App Store path (blocker check, listing check, archive)
./release.sh --live --track production --version 1.0 # archive, upload, push store/ios, submit for review (automatic release)
```

DeadBolt has **never shipped**. Today every path stops before archiving:

- There is no App Store Connect record for `com.harrisonfischberg.deadbolt`, and the bundle ID
  isn't registered. The name isn't cleared yet, so Harold creates the record himself (Apps > + >
  New App, iOS, this bundle ID), and that also makes TestFlight possible.
- `--track production` refuses while `docs/launch-blockers.md` has any `- BLOCKER:`, `- BLOCKED:`
  or `- OPEN:` line. To clear one, rewrite the line as `- DECIDED <date>:` or
  `- RESOLVED <date>:`; never delete it.
- `store/ios/` (deliver layout: `metadata/en-US/` text and URLs, `review_information/`,
  `age-rating.json`, `screenshots/en-US/`) doesn't exist yet. The release lane names the first
  file it misses.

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
the review phone number, and an app icon (none exists yet).
