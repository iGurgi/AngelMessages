# angel_messages

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## iOS builds: Xcode Cloud to TestFlight

Xcode Cloud runs `ios/ci_scripts/ci_post_clone.sh` to install Flutter, then
archives the `Runner` scheme. The workflow itself (branch, archive action,
TestFlight group) is configured in Xcode or App Store Connect, not in this repo.

The build number comes from Xcode Cloud. The version users see comes from
`version:` in `pubspec.yaml`.
