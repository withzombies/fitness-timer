# Automatic TestFlight delivery

User requests every internal build to reach Internal Testers automatically, and every external build to reach both Internal and External Testers automatically. Preserve Cloud triggers, required tests, signing and archive behavior. Configure Cloud post-actions through the supported UI, enable the internal group's automatic distribution for manual uploads where supported, and make local upload/promotion explicitly enable notification and ensure required memberships. External availability remains subject to Apple Beta App Review. Do not invite new testers or enable public links without recipient instructions.

Acceptance: saved/reloaded Cloud delivery actions, API group/notification readback, RED–GREEN policy regressions, existing tests, and idempotent verification using build42. No new Cloud run while compute capacity is exhausted.
