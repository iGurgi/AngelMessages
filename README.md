# angel_messages

Inspirational messages for Android and iOS, sent as notifications at angel times
(11:11, 12:12 and so on), every hour, or both. Users choose either schedule or
both in Settings, where they can also pick a light or dark theme or follow the
device. Messages are stored on the device, so the app works offline. The share
button sends a message's text through any app on the phone. The heart saves a
message to Favorites, which are free, unlimited and stored only on the device.

Angel Messages Plus is a one-time purchase that unlocks extras. Everything the
app offered before Plus stays free. `plusFeatures` in
`lib/features/plus/domain/plus_feature.dart` lists the extras on the Plus screen,
and should only name ones that are built:

- **Your own times and quiet hours:** add up to 10 message times such as 3:33 or
  4:44, with or without the free schedules, and set a daily period without
  messages, under Customize in Settings. If Plus is refunded, these choices are
  kept but not used.
- **Home and lock screen widgets:** see the current message on the home screen, and
  on the lock screen of iPhones with iOS 16 or later. A tap opens the message.

## Development

After changing an annotated file, regenerate the code and commit the output:

```sh
dart run build_runner build
```

New messages are downloaded once a day from `GET {base}/messages`, which returns a
JSON list of objects with `id`, `title`, `body`, `updatedAt` and
`theme`. "Check for new
messages" in Settings downloads them right away. Pass the HTTPS base address when
running or building. Without it, the app uses only the messages in
`assets/messages/seed.json`, and Settings doesn't offer the check:

```sh
flutter run --dart-define=MESSAGES_API_BASE_URL=https://api.example.com
```

### Angel Messages Plus

Plus is one non-consumable product, `angel_messages_plus`, in both stores. There
is no server or account. Whether it is owned is saved in the app's database, so
it works offline: read `plusOwned` from `UserSettings`.

- A completed purchase is saved first and then confirmed with the store. The app
  asks the store again whenever it is opened, which picks up approved, refunded
  and unconfirmed purchases.
- An empty or failed answer never removes Plus. The App Store reports refunds to
  the app; Google Play only stops listing the purchase, so Plus stays unlocked
  after a refund there.
- Only Restore Purchase may show an App Store sign-in prompt.

### Widgets

The widgets are native: `MessageWidget.kt` with Glance on Android, and
`ios/MessageWidget` with WidgetKit on iOS. After each queue refill, `WidgetUpdater`
sends them the current message and the planned ones with their times, so they
change without the app being opened. When those run out, the last one stays.
Without Plus they only get an invitation to the Plus screen.

On iOS the app and the widget share data through the App Group
`group.com.iGurgi.angelMessages`, which both need when they are signed.

## Branches and releases

| Branch | Purpose | What runs |
| --- | --- | --- |
| `claude/*`, `feature/*` | Work in progress | GitHub Actions, on pull requests into `main` |
| `main` | Merged, tested work; features may be unfinished | GitHub Actions |
| `release` | What testers have | Xcode Cloud, then TestFlight |

Pull requests build the Android app only when they change `android/`, the
dependencies or the CI workflow. Every run on `main` builds it.

Merging to `main` does not send a build to TestFlight. When `main` is ready for
testers:

1. Update `ios/TestFlight/WhatToTest.en-US.txt` for what changed since `release`
   (`git log origin/release..origin/main`), and merge it to `main`.
2. Once the newest Flutter CI run on `main` has passed, move `release` up to
   `main`. Changes to only `.md` files, `docs/`, `ios/TestFlight/` or
   `ios/ci_scripts/` don't start a run, so the newest run may be for an earlier
   commit:

```sh
git fetch origin && git push origin origin/main:release
```

Never commit to `release` directly, so that this push is always a fast-forward.
For an urgent fix, merge it to `main` and release again. Keep work that would
leave `main` unshippable for days on its own `feature/*` branch until it is done.

## iOS builds: Xcode Cloud to TestFlight

Xcode Cloud runs `ios/ci_scripts/ci_post_clone.sh` to install Flutter, then
archives the `Runner` scheme. The workflow itself (branch, archive action,
TestFlight group) is configured in Xcode or App Store Connect, not in this repo.
Its start condition should be changes to the `release` branch only.

The build number comes from Xcode Cloud. The version users see comes from
`version:` in `pubspec.yaml`.

Xcode Cloud fills in TestFlight's "What to Test" from
`ios/TestFlight/WhatToTest.en-US.txt`. Write it for testers: what to try, in
plain text, without commit titles or PR numbers.

To turn on message sync in these builds, set `MESSAGES_API_BASE_URL` as an
environment variable in the Xcode Cloud workflow. The `ci_post_clone.sh` log of
each build says whether sync is on and which address it uses.

## Android builds: Google Play

Google Play takes an app bundle signed with an upload key. The key and its
passwords stay out of git: `android/.gitignore` skips `key.properties`, `*.jks` and
`*.keystore`.

Set it up once:

1. Create the key outside the repo, and back up the file and its password:

```sh
keytool -genkeypair -v -keystore ~/angel-messages-upload.jks -storetype PKCS12 \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

2. Create `android/key.properties`. Use the full path to the key, and the same
   password twice:

```properties
storeFile=/full/path/to/angel-messages-upload.jks
storePassword=your-password
keyAlias=upload
keyPassword=your-password
```

3. Use Play App Signing when creating the app in Play Console. Google then keeps the
   key that signs what users install, and a lost upload key can be replaced.

Then build the bundle, with a higher build number for every upload. Release builds
need Java 21 or later, because Android's lint check crashes on Java 17. `flutter
doctor -v` shows which Java is used:

```sh
flutter build appbundle --release --build-number=2 \
  --dart-define=MESSAGES_API_BASE_URL=https://api.example.com
```

The result is `build/app/outputs/bundle/release/app-release.aab`. Without
`key.properties`, this command stops with an error, while other release builds use
the debug key and can't be uploaded.
