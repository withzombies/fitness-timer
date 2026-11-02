# Context

2026-10-31 user authorizes updated screenshots on the listing and first-release preparation. Reuse fresh verified outputs from `.build/native-migration/final-store-output`, captured from source5d1aea7 (the current app code;1ff02d8 changes tests/runner/docs). Both screenshot plans and all eleven output checks passed in the preceding task.

ASC app6828951924, draft version1.0.0 (`8f8760b6-ae96-4c6e-b4f1-3071ea770a57`), App Info `dc34beb7-ff89-4bab-a6fb-d6cfeba7fc6f`. Every uploaded build is INTERNAL_ONLY; none can be used for App Store submission. Cloud capacity remains exhausted until November18 or an owner plan change. No new build started.

Read complete primary Apple asset-library concept, image upload, placements and specification guides. Use current App Asset Library resources, avoiding deprecated screenshot-set APIs. Read live reference data and matched1320x2868 phone,2752x2064 iPad and416x496 watch specifications. Images are reusable across locales. The support/privacy/terms URLs all return200. User supplied review contact remains private, outside committed evidence.

Twelve ASC locales represent eleven app languages (Spanish Spain/Mexico). Version-localization creation automatically creates App Info localization; refresh before updating to avoid a duplicate. The modern age-rating override must be sent alone, without its legacy counterpart. Category Health & Fitness. After reading Apple’s exact content definition (self-care/lifestyle recommendations), health/wellness topics is false: the app provides a timer, not calorie tracking, diet advice or exercise recommendations. The initial category-based true answer was corrected. Medical-treatment/ads/UGC/social/gambling/etc are absent; age override remains NONE. Reviewer notes explain independent offline sessions, per-device settings/presets, foreground-only cues and watchOS display sleep.

App Privacy Data Not Collected is saved as a draft. The Publish dialog explicitly says publishing agrees to accuracy, applicable law and prompt future updates; it was canceled pending action-time user confirmation. User subsequently chose Free and Worldwide; both are saved and verified below.

In-app preflight: no privacy Link existed. Inspected PresetsView's native secondary NavigationStack and the watch's root mode List. Study: complete Apple SwiftUI Link and NavigationLink guides, plus App Review5.1.1(i)'s complete privacy-policy requirement. Link uses the platform URL opener; use secondary native navigation and retain existing timer layouts. This is a release prerequisite, not a new timer feature.

## Completed remote preparation

- All11 images processed to PREPARE_FOR_SUBMISSION. One first image took longer than the initial five-minute observation window; it completed without reupload/deletion. All132 placements (6phone,1iPad,4watch ×12 locales) are ACTIVE and verified in exact file order. Live placements use ACTIVE even though an Apple article illustrates older parent-state names; no processing failures were suppressed. Readbacks in ignored `.build/cloud-distribution/listing-assets-verified.json` and `listing-metadata-verified.json`.
- Promoted all11 verified generated PNGs to Marketing/AppStore. Captured main screens remain unchanged by secondary Help navigation. All slot/dimension/alpha checks pass.
- User explicitly chose Free and Worldwide. Saved0.00 base price with equalized free prices and availability in all175 Apple-supported territories, including future territories, effective after release. Public distribution and AFTER_APPROVAL retained. This does not publish the app.
- Saved the non-medical-device declaration after inspecting Apple’s definition; the standalone timer has no diagnosis/prevention/monitoring/treatment functionality. DSA account setup remains an owner task.

## In-app privacy access

RED: new phone and watch UI cases both failed because help.open did not exist, before production changes. Added shared AppInformationView with native Link controls and destination values for VoiceOver; phone access is Presets → Help, watch access is the mode list → Help. Four new labels are translated into all eleven app languages. URL handlers are native; no embedded web view or network/analytics SDK was added.

GREEN: phone Help plus all three existing preset cases pass; watch Help passes after waiting for the initial mode row and bounded collection scrolling, matching established watch tests. The first watch test assumed one immediate swipe was sufficient; failure attachments show the initial list position, not a missing production declaration. Full investigation in watch-help-investigation.md. Full platform verification completed from immutable `.build/FirstReleaseVerification`; no test skip or timeout suppression introduced.

Free pricing read-back:1manual USA point plus174 automatic territories all customerPrice0; availability175 regions on release and availableInNewTerritories=true. Business UI confirms Free Apps Agreement Active and EU DSA setup incomplete. No Paid Apps Agreement signed. All12 metadata records and all132 ordered placements read back successfully. Full phone verification passes140 tests and watch verification passes116 tests, with zero failures or skips. Reviewer notes now include both verified in-app privacy navigation routes.


## Final local verification

`Scripts/verify.sh` completed successfully against the immutable working-source snapshot: phone103 unit +37 UI, watch101 unit +15 UI,97 portable Swift and52 Python tests; both platforms Debug and Release builds. Zero compiler/linter warnings. Root formatting check covered73 files; strict lint covered72 files. Actionlint and diff whitespace checks passed. Results: `.build/FirstReleaseVerification/.build/Results/FitnessTimer-20261031T182246Z.xcresult` and `FitnessTimerWatch-20261031T184118Z.xcresult`.

Both screenshot plans reran successfully after the Help UI change, producing11 valid temporary compositions under `.build/cloud-distribution/release-screenshot-check`; platform-specific capture guards retain their existing selections. The uploaded/committed images still match the exact upload-manifest hashes. New Help navigation is outside the captured primary timer screens. No committed image was overwritten by the verification rerun.


## Privacy publication and localized image follow-up

User replied “continue” to the privacy-publishing confirmation and noted Codex is generating images for all localizations. Fresh App Store Connect UI already showed “Published a few seconds ago by Ryan Stortz,” Data Not Collected and the canonical privacy-policy URL; no additional publish click was necessary. Privacy publishing is complete.

Localized images are in progress in separate work; no completed localized output path/manifest is currently available in this task. Preserve the uploaded English placements while that generation runs. On handoff, validate image dimensions/alpha, actual language and visual quality, map every output locale to its ASC locale (including both Spanish listings), upload/process via App Asset Library, then read back ordered ACTIVE placements before marking this work complete. Do not overwrite or regenerate the other work's outputs.


## Localized screenshots uploaded and verified

2026-10-31: user asked to wait for the image work. Commits376506c andaf26cdf landed with ten translated sets; their archived task records all-language simulator capture and contact-sheet review. `python3 Scripts/store_assets.py check Marketing/AppStore` passes121 images in11 languages; all56 Python tests pass. Spot-checked German phone, Japanese AMRAP, Russian iPad and Traditional Chinese watch compositions.

Uploaded110 translated images through the current App Asset Library API; reused the11 already-uploaded English images. All121 match committed SHA-256 hashes. Apple processing took approximately15 minutes for the final Traditional Chinese watch image; it remained UPLOAD_COMPLETE without error details and ultimately reached PREPARE_FOR_SUBMISSION, with the correct watch specification. No duplicate upload, asset deletion or failure suppression was needed.

Replaced only screenshot placements for matching localizations, retaining original English image assets in the library and backing up old placements in ignored storage. Spanish Spain/Mexico share the Spanish images. Every localization has6 phone,1 iPad and4 watch images. Independent readback verified all132 placements ACTIVE, exact expected image IDs/order, and all linked images processed. Evidence: `.build/cloud-distribution/listing-localized-upload-manifest.json`, `listing-localized-placement-manifest.json`, `listing-localized-assets-verified.json`. Operations scripts and API responses remain ignored. This was a listing-only update; no App Review submission, release tag, billing change or app-source edit was made.


## Reviewed terminology refresh in progress

User reports every screenshot and marketing detail was regenerated with idiomatic terms and explicitly requests a full re-upload. Sourceaebc91b includes121 regenerated PNGs followingfdf6d6f's app/listing/caption translation review. All121 dimensions/alpha checks pass. Started fresh image reservations for every language, including English, in `.build/cloud-distribution/listing-reviewed-upload-manifest.json`; no old asset is reused by this batch. All12 marketing records (name, subtitle, description, keywords, promotional text, support/marketing/privacy URLs) were refreshed and independently read back, preserving version/release settings. Evidence: `listing-reviewed-metadata-verified.json`. All121 fresh images have now processed and matched live device specifications. Independent readback verifies every current file hash and all132 ordered ACTIVE placements across12 matching-language listings. No old image ID was reused. Previous image assets remain in the library; placement backups are retained in ignored storage. Evidence: `listing-reviewed-assets-verified.json` and `listing-reviewed-placement-manifest.json`. Local-distribution implementation and native verification continue separately; current native snapshot matches all current app/test Swift and catalog inputs.


Local fallback completed: verified eligible1.0.0(42) fromc3492fb is selected on the App Store draft and submitted for external TestFlight review (WAITING_FOR_REVIEW), with Internal TestFlight IN_BETA_TESTING. Both final IPA Info.plists and ASC encryption metadata are false. Detailed evidence and Cloud counter handoff (minimum43) are in `plans/archive/local-distribution/context.md`. The store draft remains PREPARE_FOR_SUBMISSION /AFTER_APPROVAL; no public review submission occurred.


## Build 69 and App Review submission (2026-11-01)

The owner asked for an external TestFlight build, then preparation and submission of the first release, with tags as records. DSA is confirmed complete by the owner. Live state before the work: build 65 (`49c8d72`) was approved externally; the draft selected 42; the review notes pointed to Presets → Help; and the 66 iPhone frames regenerated in `098e6da` were not uploaded (hash comparison against all upload manifests).

- `distribute.py build` chose 69, above the Cloud run numbers (up to 68). The full gate passed against the `31f1ce8` snapshot: `verification.log` and the `.xcresult` bundles are in `.build/distribution/31f1ce872430-69/`.
- `upload`, then `external`: Beta App Review APPROVED; Internal and External Testers.
- Images: `upload_help_images.py`, `place_help_images.py` and `verify_help_images.py` in `.build/cloud-distribution/`, with manifests `listing-help-*.json` and logs `upload-help.log` and `place-help.log`. Placement backups were kept, and no asset was deleted.
- Notes: `update_review_notes.py`; the previous text is in `review-notes-before-help.json`, and the read-back is in `review-notes-help-verified.json`.
- Readiness: `readiness-69.json` (all checks OK). Then `distribute.py app-store` created review submission `b30aac2a-6284-494b-a97d-56dc0b6c73b3`, which reads back as WAITING_FOR_REVIEW with build 69.
- Tags: GitHub run 41329720415 stopped because the Cloud release workflow was CANCELED. After that, the uploaded builds were still 12–69, with no new build, and the version still had build 69.

