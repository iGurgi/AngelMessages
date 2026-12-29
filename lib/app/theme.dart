import 'package:material_ui/material_ui.dart';

ThemeData buildTheme(Brightness brightness) => ThemeData(
  colorScheme: .fromSeed(seedColor: Colors.deepPurple, brightness: brightness),
);
