# Mixtape agent instructions

Read `.codex/README.md` and the relevant decisions before changing the project. Write app code in Swift and SwiftUI; never add Objective-C, UIKit, or dependencies in violation of the dependency policy. Generated development utilities that require another language belong in tools/; do not write tests for tools/. Keep tools/ and non-Swift files outside Codacy, Codecov, and GitHub language reporting. Follow the [Google Swift Style Guide](https://google.github.io/swift/). Preserve user changes, keep product claims honest, and run the relevant available checks. Document unverified platform behavior and limitations.

## Context and delegation

For prompt work, read only the selected prompt, its prerequisites and relevant decisions. A prompt is planning context, not permission to execute unrelated work. Use scoped searches and avoid rereading unchanged material. Draft tasks with a clear outcome, boundaries, prerequisites and focused acceptance checks; split large tasks at independently verifiable boundaries. Keep handoffs short: outcome, contracts, evidence and blockers.

For substantial independent work when delegation is authorized, use the configured researcher for bounded read-only questions and worker for disjoint implementation. The main agent owns interfaces, integration and verification; assign explicit file ownership and checks. Use focused verification when it adds confidence; the main-branch CI remains the full suite.

## User experience and writing

Keep user-facing flows simple and as easy to use as possible. Use plain, approachable language; explain what people need to do without exposing implementation details or technical jargon. Keep README.md relevant to app users; put developer setup, architecture, and build details in contributor or internal documentation. Do not describe planned features as available.
