import 'package:material_ui/material_ui.dart';

import 'plus_time_settings.dart';
import 'settings_section.dart';

/// The choices that come with Plus, so that Settings itself stays short.
class CustomizeScreen extends StatelessWidget {
  const CustomizeScreen({super.key});

  @override
  Widget build(BuildContext context) => const SettingsPage(
    title: 'Customize',
    children: [
      SettingsHeading('When messages arrive'),
      SettingsCard(child: PlusTimeSettings()),
    ],
  );
}
