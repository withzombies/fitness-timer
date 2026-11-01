# FIT TMR 1.0.0 release preparation

Prepared 2026-10-31 for App Store Connect app6828951924. **Submitted to App Review on 2026-11-01 with build 1.0.0 (69)**; the version is **Waiting for Review** and releases automatically after approval. It is not released yet.

## Listing and images

- All 121 screenshots across eleven languages were fully re-uploaded from the reviewed, idiomatic sourceaebc91b and processed: each language has six iPhone, one iPad and four Apple Watch images. Even English uses fresh uploads; no previous image ID was reused.
- All twelve localized listings use their matching language images; Spanish Spain/Mexico share the Spanish set. All 121 file hashes match committed images. Every image, all 132 ordered ACTIVE placements, reviewed name/subtitle/description/keywords/promotional copy and URLs were read back from Apple's API.
- Support and marketing URL: https://www.aquilon.dev/fittmr/
- Privacy URL: https://www.aquilon.dev/fittmr/privacy/
- Terms page: https://www.aquilon.dev/fittmr/terms/; Apple's standard EULA remains selected.
- Category: Health & Fitness. The questionnaire describes a timer without medical information, self-care recommendations, ads, UGC, social features or gambling. No rating override.
- Reviewer contact is configured privately; sign-in is not required. Notes explain modes, presets, per-device settings and foreground-only cues, including watchOS display sleep.
- User-selected launch configuration: **Free, worldwide** (all175 currently supported countries/regions and future territories). Release remains automatic after App Review approval.

## Submission (2026-11-01)

- **Build:** 1.0.0 (69) from `31f1ce8` (tags `release-1.0.0` and `build-69`). It passed the full local gate, then was signed, uploaded, read back as VALID and APP_STORE_ELIGIBLE, and approved by Beta App Review. It is in Internal Testers and External Testers with the updated What to Test notes. Both app bundles declare non-exempt encryption=false.
- **Screenshots:** the 66 iPhone 6.9" frames (6 × 11 languages) were regenerated for the setup-screen Help button, uploaded again, and placed in all 12 listings. Read-back: 132 ordered ACTIVE iPhone/iPad/watch placements match the committed hashes. The 3 iPhone Duo images in each listing are unchanged.
- **Review notes:** they now point to the (i) Help and Privacy button on the setup screen (About, Send Feedback, Screen Mirroring steps), and mention TV mode on iOS 27 and watch Double Tap.
- **Readiness read-back before submission:** version PREPARE_FOR_SUBMISSION / AFTER_APPROVAL, copyright set, review contact complete, no demo account, 12 complete localizations, age rating present, no other open review submission.
- **Submission:** review submission `b30aac2a-6284-494b-a97d-56dc0b6c73b3`, WAITING_FOR_REVIEW. Free, worldwide; Data Not Collected. The owner confirmed that the EU DSA declaration is complete.
- **Tags:** pushing them started the Cloud release workflow, which canceled itself (no Cloud credits). The GitHub release job then stopped with "Release Cloud workflow did not pass: CANCELED", before selecting or submitting anything. No extra build was uploaded.
- **Before Xcode Cloud delivers again:** set its Next Build Number to at least 70.

Detailed capture, API and local test evidence is in `plans/active/first-release/`; private operational responses remain in ignored build storage.
