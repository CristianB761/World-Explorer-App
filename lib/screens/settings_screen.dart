import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/settings_manager.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsManager>(context);
    final isDarkMode = settings.isDarkMode;
    final isCelsius = settings.isCelsius;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0d0d0d) : const Color(0xFFfffafa),
      appBar: AppBar(
        title: const Text(
          'Ajustes',
          style: TextStyle(
            color: Color(0xFFfffafa),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF4169e1),
        foregroundColor: isDarkMode ? const Color(0xFFfffafa) : const Color(0xFF0d0d0d),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFfffafa)),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: '',
        ),
      ),
      body: Theme(
        data: Theme.of(context).copyWith(
          switchTheme: SwitchThemeData(
            trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
              if (isDarkMode) return null;
              return const Color(0xFFfffafa);
            }),
            thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
              if (isDarkMode) return null;
              if (states.contains(WidgetState.selected)) {
                return const Color(0xFF4169e1);
              }
              return const Color(0xFF0d0d0d);
            }),
            overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
              if (isDarkMode) return null;
              return const Color(0x1A0d0d0d);
            }),
          ),
          textTheme: Theme.of(context).textTheme.apply(
            bodyColor: isDarkMode ? null : const Color(0xFF0d0d0d),
            displayColor: isDarkMode ? null : const Color(0xFF0d0d0d),
          ),
        ),
        child: ListView(
          children: [
            SwitchListTile(
              title: Text(settings.isDarkMode ? 'Modo oscuro' : 'Modo claro'),
              value: isDarkMode,
              onChanged: (_) => settings.toggleDarkMode(),
              secondary: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
              activeColor: const Color(0xFFfffafa),
              activeTrackColor: const Color(0xFF4169e1),
            ),
            Divider(
              color: const Color(0xFF696969),
              thickness: 1,
            ),
            ListTile(
              title: const Text('Unidad de temperatura'),
              subtitle: Text(
                isCelsius ? 'Celsius (°C)' : 'Fahrenheit (°F)',
                style: const TextStyle(color: Color(0xFF696969)),
              ),
              trailing: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('°C')),
                  ButtonSegment(value: false, label: Text('°F')),
                ],
                selected: {isCelsius},
                onSelectionChanged: (set) => settings.toggleUnit(),
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                    (Set<WidgetState> states) {
                      if (states.contains(WidgetState.selected)) {
                        return const Color(0xFF4169e1);
                      }
                      return isDarkMode ? null : const Color(0xFFfffafa);
                    },
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith<Color?>(
                    (Set<WidgetState> states) {
                      if (states.contains(WidgetState.selected)) {
                        return const Color(0xFFfffafa);
                      }
                      return isDarkMode ? null : const Color(0xFF0d0d0d);
                    },
                  ),
                  side: WidgetStateProperty.resolveWith<BorderSide?>(
                    (Set<WidgetState> states) {
                      return const BorderSide(color: Color(0xFF696969));
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}