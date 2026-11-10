import 'package:flutter/material.dart';

import '../navigation/app_navigator.dart';
import '../services/app_state.dart';
import '../widgets/common_widgets.dart';
import '../widgets/trip_card.dart';

/// "Saved Trips" tab.
class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Trips')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_trip_fab',
        onPressed: () => AppNav.openTripEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('New Trip'),
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final trips = appState.trips;
          if (trips.isEmpty) {
            return EmptyState(
              icon: Icons.luggage,
              title: 'No saved trips yet',
              message: 'Plan your first trip and it will appear here.',
              buttonLabel: 'Plan a Trip',
              onPressed: () => AppNav.openTripEditor(context),
            );
          }
          return ResponsiveBody(
            maxWidth: 800,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
              children: [for (final t in trips) TripCard(trip: t)],
            ),
          );
        },
      ),
    );
  }
}
