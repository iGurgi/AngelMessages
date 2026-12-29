# Design in AngelMessages

Additions to the `role-design` skill.

- Flutter, Material 3. Take colors and text styles from `ThemeData` / `ColorScheme`; no hardcoded values in widgets.
- Import Material the same way the existing code does.
- Use Cupertino behavior on iOS where users expect it (back swipe, dialogs, pickers).
- Use `SafeArea` and check small phones, the Dynamic Island and large text sizes.
- Give icons and custom controls `Semantics` labels or tooltips.
- Break large widgets into small ones and use `const` constructors.
- Dispose every `AnimationController`, and keep work out of `build()` so animations stay smooth.
- Add a widget test for each new screen.
