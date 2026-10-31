# FIT TMR 1.0.0 release preparation

Prepared 2026-10-31 for App Store Connect app6828951924. The version remains **Prepare for Submission**. It has not been submitted to App Review or released.

## Listing and images

- All 121 screenshots across eleven languages were fully re-uploaded from the reviewed, idiomatic sourceaebc91b and processed: each language has six iPhone, one iPad and four Apple Watch images. Even English uses fresh uploads; no previous image ID was reused.
- All twelve localized listings use their matching language images; Spanish Spain/Mexico share the Spanish set. All 121 file hashes match committed images. Every image, all 132 ordered ACTIVE placements, reviewed name/subtitle/description/keywords/promotional copy and URLs were read back from Apple's API.
- Support and marketing URL: https://www.aquilon.dev/fittmr/
- Privacy URL: https://www.aquilon.dev/fittmr/privacy/
- Terms page: https://www.aquilon.dev/fittmr/terms/; Apple's standard EULA remains selected.
- Category: Health & Fitness. The questionnaire describes a timer without medical information, self-care recommendations, ads, UGC, social features or gambling. No rating override.
- Reviewer contact is configured privately; sign-in is not required. Notes explain modes, presets, per-device settings and foreground-only cues, including watchOS display sleep.
- User-selected launch configuration: **Free, worldwide** (all175 currently supported countries/regions and future territories). Release remains automatic after App Review approval.

## Before the first release

**Privacy is complete:** App Store Connect confirms **Data Not Collected** is published, with the correct privacy-policy URL (verified 2026-10-31). Localized image upload and placement verification are complete.

1. Complete the account's EU Digital Services Act status/verification in App Store Connect Business for worldwide distribution. Business identity and public contact declarations belong to the account owner.
2. Review the complete submission after beta testing, then use the established release-tag workflow or explicit local `app-store` command when ready. No public App Review submission or release tag was made during preparation.

**Build preparation is complete:** locally verified **1.0.0 (42)** is processed and App Store eligible, selected on the draft, and remains available internally. Newer1.0.0(50) is internally available and submitted for external TestFlight review;42’s pending beta submission was withdrawn without expiring it. The App Store draft still selects42. Both app bundles declare non-exempt encryption=false. See `docs/local-distribution.md` for the fallback workflow. Cloud capacity remains exhausted; both final Cloud Default results are still required as separate migration evidence when Cloud resumes, rather than inferred from local success.

Detailed capture, API and local test evidence is in `plans/active/first-release/`; private operational responses remain in ignored build storage.
