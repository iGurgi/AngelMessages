#!/bin/sh

# Xcode Cloud runs this after cloning the repo and before xcodebuild.
# It installs Flutter and generates the files Xcode needs that aren't in git.

set -e

# Message sync needs MESSAGES_API_BASE_URL, set in the Xcode Cloud workflow. The
# app hides sync when the address is missing or unusable, and the archive log
# hides it too, so say here what this build gets. The address isn't a secret.
# Spaces pasted around it would make it unusable, so trim them off both ends.
messages_url="${MESSAGES_API_BASE_URL:-}"
messages_url="${messages_url#"${messages_url%%[![:space:]]*}"}"
messages_url="${messages_url%"${messages_url##*[![:space:]]}"}"
echo "Workflow: ${CI_WORKFLOW:-unknown}, build: ${CI_BUILD_NUMBER:-unknown}"
case "$messages_url" in
  *[[:space:]]*)
    echo "error: MESSAGES_API_BASE_URL must not contain spaces, but is: $messages_url"
    exit 1
    ;;
  https://[!/]*) echo "Message sync is on: $messages_url" ;;
  '') echo "warning: Message sync is off, as MESSAGES_API_BASE_URL is not set" ;;
  *)
    echo "error: MESSAGES_API_BASE_URL must start with https:// and a host, but is: $messages_url"
    exit 1
    ;;
esac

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
flutter build ios --config-only --release --no-codesign \
  --build-number="${CI_BUILD_NUMBER:-1}" \
  --dart-define=MESSAGES_API_BASE_URL="$messages_url"
