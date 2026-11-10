import 'package:flutter/material.dart';

import '../data/destinations_data.dart';
import '../navigation/app_navigator.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';
import '../widgets/net_image.dart';

class TripDetailScreen extends StatelessWidget {
  final String tripId;
  const TripDetailScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final trip = appState.tripById(tripId);
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Trip')),
            body: const EmptyState(
              icon: Icons.luggage,
              title: 'Trip not found',
              message: 'This trip has been deleted.',
            ),
          );
        }
        final dest = destinationById(trip.destinationId);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Trip Details'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit),
                onPressed: () => AppNav.openTripEditor(context, trip: trip),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final deleted = await confirmDeleteTrip(context, trip);
                  if (deleted && context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
          ),
          body: ResponsiveBody(
            maxWidth: 800,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    height: 170,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        NetImage(
                          url: dest?.imageUrl ?? '',
                          width: double.infinity,
                          height: double.infinity,
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.center,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0xCC000000)],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          bottom: 14,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trip.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${plural(trip.dayCount, 'Day')} • ${plural(trip.placeCount, 'Place')}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.place, size: 18, color: AppColors.ocean),
                    const SizedBox(width: 6),
                    Text(
                      dest?.name ?? 'Unknown destination',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    const Icon(Icons.calendar_today, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${formatShortDate(trip.startDate)} - ${formatDate(trip.endDate)}',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    if (dest != null)
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            AppNav.openWeather(context, destination: dest),
                        icon: const Icon(Icons.wb_sunny),
                        label: const Text('Weather'),
                      ),
                    if (dest != null)
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            AppNav.openNearby(context, destination: dest),
                        icon: const Icon(Icons.restaurant),
                        label: const Text('Nearby'),
                      ),
                    FilledButton.tonalIcon(
                      onPressed: () => AppNav.openBudget(context),
                      icon: const Icon(Icons.calculate),
                      label: const Text('Budget'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < trip.days.length; i++)
                  _DaySection(
                    dayNumber: i + 1,
                    date: trip.startDate.add(Duration(days: i)),
                    placeIds: trip.days[i],
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => AppNav.openTripEditor(context, trip: trip),
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit Trip'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DaySection extends StatelessWidget {
  final int dayNumber;
  final DateTime date;
  final List<String> placeIds;
  const _DaySection({
    required this.dayNumber,
    required this.date,
    required this.placeIds,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.radio_button_checked,
                  color: AppColors.ocean,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'Day $dayNumber',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatShortDate(date),
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (placeIds.isEmpty)
              const Padding(
                padding: EdgeInsets.only(left: 26),
                child: Text(
                  'No places planned for this day',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              for (var i = 0; i < placeIds.length; i++)
                _row(context, i, placeIds[i], i == placeIds.length - 1),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, int index, String id, bool last) {
    final place = placeById(id);
    return InkWell(
      onTap: place == null ? null : () => AppNav.openMap(context, place: place),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 18,
              child: Column(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: const BoxDecoration(
                      color: AppColors.sky,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (!last)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: AppColors.sky.withValues(alpha: 0.5),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place?.name ?? 'Unknown place',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      timeSlot(index),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
