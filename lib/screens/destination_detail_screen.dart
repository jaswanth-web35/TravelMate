import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../navigation/app_navigator.dart';
import '../widgets/common_widgets.dart';
import '../widgets/destination_widgets.dart';
import '../widgets/favourite_button.dart';
import '../widgets/net_image.dart';

class DestinationDetailScreen extends StatelessWidget {
  final Destination destination;
  const DestinationDetailScreen({super.key, required this.destination});

  @override
  Widget build(BuildContext context) {
    final d = destination;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black87),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(6),
                child: FavouriteButton(id: d.id, onImage: true),
              ),
              const SizedBox(width: 6),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: NetImage(
                  url: d.imageUrl,
                  width: double.infinity,
                  height: double.infinity),
            ),
          ),
          SliverToBoxAdapter(
            child: ResponsiveBody(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.name,
                        style: const TextStyle(
                            fontSize: 28, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('${d.tagline} • ${d.state}',
                        style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 14),
                    Text(d.description, style: const TextStyle(height: 1.4)),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: () =>
                              AppNav.openMap(context, destination: d),
                          icon: const Icon(Icons.map),
                          label: const Text('View on Map'),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              AppNav.openWeather(context, destination: d),
                          icon: const Icon(Icons.wb_sunny),
                          label: const Text('Weather'),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () =>
                              AppNav.openNearby(context, destination: d),
                          icon: const Icon(Icons.restaurant),
                          label: const Text('Nearby'),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => AppNav.openTripEditor(context,
                              destinationId: d.id),
                          icon: const Icon(Icons.calendar_month),
                          label: const Text('Plan Trip'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Text('Tourist Places',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    for (final p in d.places) PlaceTile(place: p),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
