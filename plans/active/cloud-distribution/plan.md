# Xcode Cloud distribution

Configure internal TestFlight for each build, external TestFlight for every tag, and App Store release for release tags. Preserve both Default workflows as required migration verification (iOS/iPad/watch tests and existing Archive). Use pinned Xcode 27.2 RC (27B48), matching local Xcode. Coordinate validated commit with the parent before starting builds. Keep credentials outside the repository. No tags currently exist; tag convention awaits user guidance.

Acceptance: read back workflow changes; build intended implementation using Xcode Cloud; verify successful required Default actions and a processed internal TestFlight build. Report external review, App Store metadata or approval blockers honestly.
