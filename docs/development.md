# Development setup

Open `Mixtape.xcodeproj` in Xcode with the iOS and macOS 27 SDKs. Select the shared **Mixtape** scheme and an iPhone simulator or My Mac, then build and test. The bundle identifier is a placeholder; change it and select your signing team before running on a signed device. Provisioning and fastlane setup are deferred.

Each app target build increments a machine-local counter and writes it to the built app’s `CFBundleVersion`. The counter lives in `~/Library/Application Support/Mixtape/build-number` and is not committed. It is unique only on that machine; releases will need a centrally assigned build number.

Use Swift and SwiftUI for application code, and do not introduce Objective-C or UIKit. Prefer Apple frameworks and local processing. For external libraries, prioritize MIT licenses; if a suitable MIT library is unavailable, build our own library in its own repository. Never commit credentials, profiles, listening history, or generated build artifacts.

Generated development utilities that require a language other than Swift belong in `tools/`. Do not write tests for `tools/`. Codacy and Codecov cover Swift code outside `tools/`; when adding a Swift source root, update the explicit Codacy allowlist in `.codacy.yml`. GitHub language statistics also exclude non-Swift files and `tools/`.
