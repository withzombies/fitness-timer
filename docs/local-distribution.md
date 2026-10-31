# Build and distribute from this Mac

Local distribution uses Xcode27.2 and App Store Connect without consuming Xcode Cloud compute hours. All local uploads are App Store eligible; assigning a build to Internal Testers does not expose it externally or submit it to App Review.

## Setup

Select Xcode27.2 and install the iOS/watchOS runtimes, SwiftFormat and SwiftLint used by `Scripts/verify.sh`. Use the existing Aquilon team (`ZHKQWG3G6W`) and automatic signing. Xcode may create the needed distribution certificate/profile during export. Certificate permissions or account agreements must be resolved before export; never revoke existing certificates as a workaround.

Use the existing App Store Connect API key file outside the repository. Set `APPSTORE_CONNECT_API_KEY_ID` and `APPSTORE_CONNECT_ISSUER_ID`; optionally set `APPSTORE_CONNECT_API_KEY_PATH` to its `.p8` file. Otherwise the command locates the unique matching `AuthKey_<key ID>.p8` under `~/.appstoreconnect/`. Keep Apple's `AuthKey_<key ID>.p8` file name; the uploader uses that same file's directory. No password or private key goes in a command argument or tracked file.

The API client needs `PyJWT[crypto]==2.15.1` in the Python environment used to run the command. Install it in your existing environment or a virtual environment outside tracked source. Normal verification tests do not need Apple credentials or make Apple requests.

## Build and install through Internal TestFlight

Commit the intended source first. The build command rejects outstanding tracked or untracked changes. Ignored build artifacts do not count.

```sh
python3 Scripts/distribute.py build
python3 Scripts/distribute.py upload --manifest .build/distribution/<commit>-<build>/manifest.json
```

`build` snapshots the committed revision, runs the full verification suite (including both native platforms), archives the phone app with its watch companion, exports the signed IPA and checks the exported bundle. Use `SIMULATOR_ID` and `WATCH_SIMULATOR_ID` to select the verification destinations, just as with `Scripts/verify.sh`. After shared source checks, iOS and watchOS verification overlap using separate derived data and simulator destinations. Both results must pass; their logs and `.xcresult` bundles remain under the snapshot’s `.build/Results/Verification-*/` directory. The longer serial iOS UI matrix still determines most of the elapsed time; parallel platform work does not make that matrix itself faster.

The command prints the actual manifest path. Keep the entire directory: it contains the source archive, verification evidence, `.xcarchive`, dSYMs, IPA, hashes and delivery logs. Upload verifies those artifacts again, validates the IPA with Apple's uploader, uploads it, waits for the exact app/version/build to process, enables automatic tester notification, saves tester notes and confirms Internal Testers membership. Open TestFlight with the invited Apple ID on your phone to install it. An API group-membership check does not prove installation on your physical device.

Build numbers default to one above the observed uploaded numbers and phone Cloud run numbers. `build --build-number <integer>` accepts a higher explicit number. Upload refuses an already-occupied number. If another producer takes the number before upload, build a fresh archive with a new number; do not edit an IPA or its manifest.

## Resume and promote

Rerun the same upload command after a processing timeout. Once the uploader confirms acceptance it checks for that exact build instead of sending another copy. An attempted upload without confirmed acceptance stops for delivery-log inspection; it never adopts another producer's matching build or sends a duplicate. If an upload failed before Apple accepted it, inspect `upload.log` and delivery status before rebuilding with a fresh number; an uncertain result must never cause an automatic duplicate upload. Default processing wait is60 minutes; `--timeout-seconds` accepts1–7200 seconds.

External and App Store delivery are separate explicit actions on an already-verified Internal TestFlight build:

```sh
python3 Scripts/distribute.py external --manifest .build/distribution/<commit>-<build>/manifest.json
python3 Scripts/distribute.py app-store --manifest .build/distribution/<commit>-<build>/manifest.json
```

`external` requests Beta App Review when needed, enables automatic tester notification and confirms the exact build belongs to both Internal Testers and External Testers. Repeating it repairs missing membership even if the manifest previously recorded internal delivery. Apple review and actual tester membership control delivery; the command does not invite testers or enable public links.

`app-store` submits the matching prepared iOS version for App Review and selects release after approval. Run it only when ready for review/release and account/listing requirements are complete. It reuses the existing idempotent submission helper; it does not create a release tag or wait for Cloud. Neither upload nor external testing submits the app to App Review.

## Return to Cloud

Local commands do not change Cloud workflows, tag triggers or their verification requirements. Cloud uses its own integer counter. **Before resuming Cloud delivery**, open the phone product's Xcode Cloud Settings → Build Number and set Next Build Number above the highest locally uploaded number and any already-assigned Cloud run numbers. Each local upload prints its minimum next value; if Cloud has advanced further, retain the higher value. This prevents a future Cloud run from reusing a local number.

Do not run local and Cloud producers concurrently for the same marketing version. Number checks detect existing conflicts but are not a server-side reservation. A failed/conflicting upload remains a failure, not a successful delivery.

References: [Apple distribution](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases/), [uploading builds](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/), [automatic distribution signing](https://help.apple.com/xcode/mac/current/en.lproj/devff5ececf8.html), [Cloud numbering](https://developer.apple.com/documentation/xcode/setting-the-next-build-number-for-xcode-cloud-builds/).


## Verified delivery

On2026-10-31, these commands built revision `c3492fb` and uploaded **1.0.0 (42)** with all451 tests passing. Apple reports VALID and APP_STORE_ELIGIBLE, with non-exempt encryption=false. Internal Testers can access it; External Testers is assigned and Beta App Review is WAITING_FOR_REVIEW. The external group currently has no testers. No tag was required.

The manifest is `.build/distribution/c3492fbfea38-42/manifest.json`. Retain the complete artifact directory. The minimum next Cloud build number is43; the last assigned run observed during this handoff was41.
