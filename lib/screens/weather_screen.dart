import 'package:flutter/material.dart';

import '../data/destinations_data.dart';
import '../models/destination.dart';
import '../services/app_state.dart';
import '../services/weather_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';

class WeatherScreen extends StatefulWidget {
  final Destination? destination;
  const WeatherScreen({super.key, this.destination});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Destination _dest;
  late Future<WeatherData> _future;

  @override
  void initState() {
    super.initState();
    _dest = widget.destination ?? kDestinations.first;
    _future = WeatherService.fetch(_dest.lat, _dest.lng);
  }

  void _load() {
    setState(() {
      _future = WeatherService.fetch(_dest.lat, _dest.lng);
    });
  }

  void _choose(Destination d) {
    _dest = d;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_dest.name)),
      body: ResponsiveBody(
        maxWidth: 700,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final d in kDestinations)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(d.name),
                        selected: d.id == _dest.id,
                        onSelected: (_) => _choose(d),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FutureBuilder<WeatherData>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LoadingView(message: 'Getting live weather...');
                }
                if (snapshot.hasError) {
                  final e = snapshot.error;
                  return ErrorView(
                    message: e is WeatherException
                        ? e.message
                        : 'Something went wrong. Please try again.',
                    onRetry: _load,
                  );
                }
                return _WeatherView(weather: snapshot.data!, dest: _dest);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherView extends StatelessWidget {
  final WeatherData weather;
  final Destination dest;
  const _WeatherView({required this.weather, required this.dest});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.oceanGradient,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                children: [
                  Text(dest.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(weather.icon, size: 68, color: Colors.amber),
                      const SizedBox(width: 16),
                      Text(appState.formatTemp(weather.temperature),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 52,
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                  Text(weather.description,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _InfoTile(
                      icon: Icons.water_drop,
                      color: AppColors.ocean,
                      label: 'Humidity',
                      value: '${weather.humidity}%'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoTile(
                      icon: Icons.air,
                      color: AppColors.green,
                      label: 'Wind',
                      value: '${weather.windKmh.round()} km/h'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final d in weather.daily)
                  Expanded(
                    child: Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          children: [
                            Text(weekdayShort[d.date.weekday - 1],
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Icon(WeatherService.iconFor(d.code),
                                color: AppColors.orange),
                            const SizedBox(height: 6),
                            Text(appState.formatTemp(d.maxTemp)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            const Text('Live data from Open-Meteo.com',
                style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        );
      },
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _InfoTile(
      {required this.icon,
      required this.color,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
                Text(value,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
