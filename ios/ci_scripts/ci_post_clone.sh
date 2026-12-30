#!/bin/sh

# Xcode Cloud runs this after cloning the repo and before xcodebuild.
# It installs Flutter and generates the files Xcode needs that aren't in git.

set -e

cd "$CI_PRIMARY_REPOSITORY_PATH"

# Keep this version in sync with .github/workflows/flutter-ci.yml.
git clone https://github.com/flutter/flutter.git --depth 1 -b 3.50.4 "$HOME/flutter"
export PATH="$HOME/flutter/bin:$PATH"

flutter precache --ios
flutter pub get

# CocoaPods is only needed once a plugin without Swift Package Manager support
# is added, at which point Flutter creates ios/Podfile.
if [ -f ios/Podfile ]; then
  HOMEBREW_NO_AUTO_UPDATE=1 brew install cocoapods
fi

# Generates the Xcode config (and runs `pod install` if there is a Podfile)
# without building. Xcode Cloud does the archive and signing itself.
# Set MESSAGES_API_BASE_URL in the Xcode Cloud workflow to turn on message sync.
flutter build ios --config-only --release --no-codesign \
  --build-number="${CI_BUILD_NUMBER:-1}" \
  --dart-define=MESSAGES_API_BASE_URL="${MESSAGES_API_BASE_URL:-}"
