# Planning in AngelMessages

Additions to the `role-plan` skill.

- Flutter app for **Android and iOS** only. Do not plan Linux, web or desktop work.
- Libraries already chosen: Riverpod (with code generation) for state, go_router for navigation, freezed and json_serializable for models, dio for HTTP. Do not introduce an alternative without saying why.
- Take versions from `pubspec.yaml` and `pubspec.lock`.
- Put new features in `lib/features/<feature>/` with `domain`, `data`, `application` and `presentation` folders.
- After changing an annotated file, the plan includes running `dart run build_runner build`.
- For each feature, cover what differs between Android and iOS (permissions, notifications, background work), and what happens offline.
