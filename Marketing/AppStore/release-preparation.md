# FIT TMR 1.0.0 release preparation

Prepared 2026-10-31 for App Store Connect app6828951924. The version remains **Prepare for Submission**. It has not been submitted to App Review or released.

## Listing and images

- Eleven verified generated screenshots are uploaded to the App Asset Library, processed and attached in file order: six iPhone, one iPad, four Apple Watch.
- All twelve localized listings currently reuse those English images (eleven app languages, with Spanish Spain/Mexico variants). Codex is generating locale-specific replacements in separate work; upload and verify those when ready. Every image, placement, order, translated subtitle/copy and URL was read back from Apple's API. Placement state is ACTIVE.
- Support and marketing URL: https://www.aquilon.dev/fittmr/
- Privacy URL: https://www.aquilon.dev/fittmr/privacy/
- Terms page: https://www.aquilon.dev/fittmr/terms/; Apple's standard EULA remains selected.
- Category: Health & Fitness. The questionnaire describes a timer without medical information, self-care recommendations, ads, UGC, social features or gambling. No rating override.
- Reviewer contact is configured privately; sign-in is not required. Notes explain modes, presets, per-device settings and foreground-only cues, including watchOS display sleep.
- User-selected launch configuration: **Free, worldwide** (all175 currently supported countries/regions and future territories). Release remains automatic after App Review approval.

## Before the first release

1. Validate and upload the localized images being generated, then verify processing, language and ordered placements for each listing. The current English images remain in place until replacements are ready.

   **Privacy is complete:** App Store Connect confirms **Data Not Collected** is published, with the correct privacy-policy URL (verified 2026-10-31).
2. Complete the account's EU Digital Services Act status/verification in App Store Connect Business for worldwide distribution. Business identity and public contact declarations belong to the account owner.
3. Upload an **App Store eligible** build containing the in-app Help/privacy links, then select it for version1.0.0. All existing uploads are INTERNAL_ONLY and cannot be submitted to the App Store. Cloud capacity is exhausted, with a displayed November18 renewal; no subscription change was made.
4. Obtain both final Cloud Default results and clear any region-specific requirements Apple presents for worldwide availability. Do not infer Cloud success from local builds or archive upload.
5. Review the complete submission, then use the established release-tag workflow when ready. No release tag, App Review submission, or billing change was made during preparation.

Detailed capture, API and local test evidence is in `plans/active/first-release/`; private operational responses remain in ignored build storage.
