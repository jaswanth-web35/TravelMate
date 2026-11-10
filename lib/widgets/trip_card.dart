import 'package:flutter/material.dart';

import '../data/destinations_data.dart';
import '../models/trip.dart';
import '../navigation/app_navigator.dart';
import '../utils/helpers.dart';
import 'net_image.dart';

/// Card for one saved trip (Saved Trips screen).
class TripCard extends StatelessWidget {
  final Trip trip;
  const TripCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final dest = destinationById(trip.destinationId);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () => AppNav.openTripDetail(context, trip),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              NetImage(
                  url: dest?.imageUrl ?? '', width: 84, height: 84, radius: 16),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trip.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(
                        '${plural(trip.dayCount, 'Day')} • ${plural(trip.placeCount, 'Place')}',
                        style: const TextStyle(color: Colors.grey)),
                    Text(
                        '${formatShortDate(trip.startDate)} - ${formatShortDate(trip.endDate)}',
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 6),
                    FilledButton.tonal(
                      style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 22, vertical: 8),
                          minimumSize: const Size(0, 36)),
                      onPressed: () => AppNav.openTripDetail(context, trip),
                      child: const Text('View'),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    AppNav.openTripEditor(context, trip: trip);
                  } else if (value == 'delete') {
                    confirmDeleteTrip(context, trip);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
