import 'package:flutter/material.dart';

import '../data/destinations_data.dart';
import '../navigation/app_navigator.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/destination_widgets.dart';
import '../widgets/net_image.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final featured = kDestinations.map((d) => d.places.first).toList();

    return Scaffold(
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const _HomeHero(),
            const SizedBox(height: 18),
            const _QuickAccess(),
            SectionHeader(
              title: 'Popular Destinations',
              actionLabel: 'See All',
              onAction: () => AppNav.openSearch(context),
            ),
            SizedBox(
              height: 210,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: kDestinations.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) => DestinationCard(
                  destination: kDestinations[i],
                  width: 160,
                  height: 210,
                ),
              ),
            ),
            const SectionHeader(title: 'Featured Tourist Locations'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LayoutBuilder(
                builder: (context, c) {
                  final cols = c.maxWidth >= 700 ? 2 : 1;
                  final w = (c.maxWidth - (cols - 1) * 12) / cols;
                  return Wrap(
                    spacing: 12,
                    children: [
                      for (final p in featured)
                        SizedBox(
                          width: w,
                          child: PlaceTile(
                            place: p,
                            subtitle:
                                '${destinationById(p.destinationId)?.name ?? ''} • ${p.category}',
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: SizedBox(
        height: 290,
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetImage(
              url: kDestinations[1].imageUrl,
              width: double.infinity,
              height: double.infinity,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.deepOcean.withValues(alpha: 0.65),
                    AppColors.ocean.withValues(alpha: 0.3),
                    Colors.black.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Transform.rotate(
                          angle: -0.6,
                          child: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'TravelMate',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    ListenableBuilder(
                      listenable: appState,
                      builder: (context, _) {
                        final first = appState.profile.name
                            .trim()
                            .split(' ')
                            .first;
                        return Text(
                          'Welcome, $first!',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      },
                    ),
                    const Text(
                      'Explore the World',
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                    const SizedBox(height: 14),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(30),
                        onTap: () => AppNav.openSearch(context),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search, color: Colors.grey),
                              SizedBox(width: 10),
                              Text(
                                'Search destinations...',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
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

class _QuickData {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _QuickData(this.label, this.icon, this.color, this.onTap);
}

class _QuickAccess extends StatelessWidget {
  const _QuickAccess();

  @override
  Widget build(BuildContext context) {
    final items = <_QuickData>[
      _QuickData(
        'Plan Trip',
        Icons.calendar_month,
        AppColors.orange,
        () => AppNav.openTripEditor(context),
      ),
      _QuickData(
        'Map',
        Icons.map,
        AppColors.pink,
        () => AppNav.goToTab(context, 1),
      ),
      _QuickData(
        'Weather',
        Icons.wb_sunny,
        AppColors.sky,
        () => AppNav.openWeather(context),
      ),
      _QuickData(
        'Nearby',
        Icons.restaurant,
        AppColors.green,
        () => AppNav.openNearby(context),
      ),
      _QuickData(
        'Budget',
        Icons.calculate,
        AppColors.purple,
        () => AppNav.openBudget(context),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: item.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(item.icon, color: item.color, size: 28),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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
