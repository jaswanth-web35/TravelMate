import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../utils/app_config.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
            'This deletes all saved trips, favourites, budget and profile details.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Clear')),
        ],
      ),
    );
    if (ok == true) {
      await appState.clearAll();
      if (context.mounted) showSnack(context, 'All saved data cleared');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ResponsiveBody(
        maxWidth: 600,
        child: ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.dark_mode),
                        title: const Text('Dark mode'),
                        value: appState.darkMode,
                        onChanged: appState.setDarkMode,
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.thermostat),
                        title: const Text('Show temperature in °F'),
                        subtitle: const Text('Off = °C'),
                        value: appState.useFahrenheit,
                        onChanged: appState.setFahrenheit,
                      ),
                      ListTile(
                        leading: const Icon(Icons.map),
                        title: const Text('Map provider'),
                        subtitle: Text(AppConfig.useGoogleMapsOnAndroid
                            ? 'Google Maps (Android) / OpenStreetMap (Windows)'
                            : 'OpenStreetMap'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: ListTile(
                    leading:
                        const Icon(Icons.delete_forever, color: Colors.red),
                    title: const Text('Clear all saved data'),
                    onTap: () => _confirmClear(context),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
