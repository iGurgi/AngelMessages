# Review in AngelMessages

Additions to the `role-review` skill. These are things to look for; the skill's approval bar still decides what blocks.

- Rebuilds: missing `const`, state held higher than needed, missing keys on list items.
- Riverpod: `ref.read` in `build` where `ref.watch` is needed; providers scoped wrongly.
- Main isolate: heavy parsing or computation that belongs in `compute()` or an isolate.
- Leaks: controllers, stream subscriptions and listeners that are never disposed or cancelled.
- Async: `BuildContext` used after an `await` without checking `mounted`; errors from async calls not handled.
- Null safety: `!` used where the value can really be null.
- Storage and network: sensitive values belong in secure storage; HTTPS only.
- Generated files (`*.g.dart`, `*.freezed.dart`): review the source, and flag output that looks out of date.
- `flutter analyze` and `flutter test` must pass without `|| true`, skipped tests or new `// ignore` lines added to get there.
