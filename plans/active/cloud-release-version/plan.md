# Xcode Cloud marketing versions

Resolve the next major marketing version from the US App Store listing when Xcode Cloud archives for delivery. Keep branch and tag triggers in App Store Connect as configured. Write the version only in the Cloud checkout, at the shared setting inherited by the phone, watch, and widget targets. For an App Store release tag, require its version to match the next major version.

Keep the checked-in version at 2.0.0 for local builds. Stop delivery if the lookup fails or the response cannot be verified. The public lookup can lag approval, so verify the first real archive and its processing before claiming the change is live.
