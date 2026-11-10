import 'package:flutter/material.dart';

import '../navigation/app_navigator.dart';
import '../services/app_state.dart';
import '../widgets/common_widgets.dart';
import '../widgets/destination_widgets.dart';

/// "My Favourites" tab.
class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite, color: Colors.red),
            SizedBox(width: 8),
            Text('My Favourites'),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final dests = appState.favouriteDestinations;
          final places = appState.favouritePlaces;

          if (dests.isEmpty && places.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border,
              title: 'No favourites yet',
              message:
                  'Tap the heart on any destination or place to save it here.',
              buttonLabel: 'Explore Destinations',
              onPressed: () => AppNav.openSearch(context),
            );
          }

          return ResponsiveBody(
            maxWidth: 800,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                if (dests.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Destinations',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                  ),
                  for (final d in dests)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DestinationCard(
                          destination: d, width: double.infinity, height: 170),
                    ),
                ],
                if (places.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Places',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                  ),
                  for (final p in places) PlaceTile(place: p),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
