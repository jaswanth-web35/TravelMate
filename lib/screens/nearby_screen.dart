import 'package:flutter/material.dart';

import '../data/destinations_data.dart';
import '../models/destination.dart';
import '../services/nearby_service.dart';
import '../theme/app_theme.dart';
import '../utils/geo.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';

class NearbyScreen extends StatefulWidget {
  final Destination? destination;
  const NearbyScreen({super.key, this.destination});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  late Destination _dest;
  NearbyCategory _cat = NearbyCategory.hotels;
  bool _demo = false;
  late Future<List<NearbyPlace>> _future;

  @override
  void initState() {
    super.initState();
    _dest = widget.destination ?? kDestinations.first;
    _future = _create();
  }

  Future<List<NearbyPlace>> _create() {
    if (_demo) {
      return Future<List<NearbyPlace>>.value(NearbyService.demo(_dest, _cat));
    }
    return NearbyService.fetch(_dest.lat, _dest.lng, _cat);
  }

  void _reload() {
    setState(() {
      _future = _create();
    });
  }

  void _setCategory(NearbyCategory c) {
    _cat = c;
    _demo = false;
    _reload();
  }

  void _setDestination(Destination d) {
    _dest = d;
    _demo = false;
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Places'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
        ],
      ),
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
                        onSelected: (_) => _setDestination(d),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _catButton(
                  'Hotels',
                  Icons.hotel,
                  AppColors.ocean,
                  NearbyCategory.hotels,
                ),
                _catButton(
                  'Restaurants',
                  Icons.restaurant,
                  AppColors.orange,
                  NearbyCategory.restaurants,
                ),
                _catButton(
                  'Attractions',
                  Icons.attractions,
                  AppColors.green,
                  NearbyCategory.attractions,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_demo)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'DEMO DATA - sample names, not real businesses. Shown because live data could not be loaded.',
                      ),
                    ),
                  ],
                ),
              ),
            FutureBuilder<List<NearbyPlace>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LoadingView(message: 'Finding nearby places...');
                }
                if (snapshot.hasError) {
                  final e = snapshot.error;
                  return ErrorView(
                    message: e is NearbyException
                        ? e.message
                        : 'Something went wrong. Please try again.',
                    onRetry: _reload,
                    extraLabel: 'Show demo data',
                    onExtra: () {
                      _demo = true;
                      _reload();
                    },
                  );
                }
                final items = snapshot.data!;
                if (items.isEmpty) {
                  return const SizedBox(
                    height: 260,
                    child: EmptyState(
                      icon: Icons.location_off,
                      title: 'Nothing found nearby',
                      message: 'No places of this type were found within 4 km. Try another category.',
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${items.length} places near ${_dest.name} centre',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    for (final p in items) _tile(p),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _catButton(
    String label,
    IconData icon,
    Color color,
    NearbyCategory cat,
  ) {
    final selected = _cat == cat;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _setCategory(cat),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: selected ? color : color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : color,
                size: 30,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(NearbyPlace p) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(
          _cat == NearbyCategory.hotels
              ? Icons.hotel
              : _cat == NearbyCategory.restaurants
              ? Icons.restaurant
              : Icons.attractions,
          color: AppColors.ocean,
        ),
        title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${formatDistance(p.distanceKm)} from city centre${p.detail != null ? ' • ${p.detail}' : ''}',
        ),
        trailing: IconButton(
          tooltip: 'Directions',
          icon: const Icon(Icons.directions, color: AppColors.ocean),
          onPressed: () => openDirections(context, p.lat, p.lng),
        ),
      ),
    );
  }
}
