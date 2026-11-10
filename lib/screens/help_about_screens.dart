import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/app_config.dart';
import '../widgets/common_widgets.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = <List<String>>[
    [
      'How do I plan a trip?',
      'Open the Trips tab (or Plan Trip on Home), tap New Trip, enter a name, choose a destination and dates, then add places to each day and tap Save Trip.'
    ],
    [
      'How do I save a favourite?',
      'Tap the heart icon on any destination or place. Open the Favourites tab to see them all.'
    ],
    [
      'Why does weather need internet?',
      'Weather is live data from Open-Meteo, so an internet connection is required. If it fails, tap Retry.'
    ],
    [
      'How do I get directions?',
      'Open the Map, tap a marker, then tap Directions. It opens Google Maps.'
    ],
    [
      'Is my data safe if I close the app?',
      'Yes. Trips, favourites, budget and profile are saved on your device.'
    ],
    [
      'The map location button does not work',
      'Allow location permission and turn on GPS / location services on your device.'
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ResponsiveBody(
        maxWidth: 650,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final f in _faqs)
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: Text(f[0],
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  childrenPadding:
                      const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(f[1])],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About App')),
      body: ResponsiveBody(
        maxWidth: 600,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                    gradient: AppColors.oceanGradient, shape: BoxShape.circle),
                child: Transform.rotate(
                  angle: -0.6,
                  child: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 54),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(AppConfig.appName,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic)),
            const Text(AppConfig.tagline,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16)),
            const Text('Version ${AppConfig.version}',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            const Text(
                'TravelMate helps you explore destinations, view them on a map, plan day-by-day trips, save favourites, check live weather, find nearby places and estimate your travel budget.',
                style: TextStyle(height: 1.4)),
            const SizedBox(height: 16),
            const Text('Credits',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 6),
            const Text(
                '• Maps: OpenStreetMap contributors / Google Maps\n'
                '• Weather: Open-Meteo.com\n'
                '• Nearby places: OpenStreetMap (Overpass API)\n'
                '• Built with Flutter & Dart',
                style: TextStyle(height: 1.6)),
          ],
        ),
      ),
    );
  }
}
