import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../navigation/app_navigator.dart';
import 'favourite_button.dart';
import 'net_image.dart';

/// Big photo card (used on Home and Favourites).
class DestinationCard extends StatelessWidget {
  final Destination destination;
  final double? width;
  final double height;

  const DestinationCard({
    super.key,
    required this.destination,
    this.width,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: Colors.white,
        elevation: 3,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => AppNav.openDestination(context, destination),
          child: Stack(
            fit: StackFit.expand,
            children: [
              NetImage(
                url: destination.imageUrl,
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
                top: 8,
                right: 8,
                child: FavouriteButton(
                    id: destination.id, onImage: true, size: 20),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800),
                    ),
                    Text(
                      destination.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small row card for a destination (used in Search).
class DestinationTile extends StatelessWidget {
  final Destination destination;
  const DestinationTile({super.key, required this.destination});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: () => AppNav.openDestination(context, destination),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              NetImage(
                  url: destination.imageUrl, width: 72, height: 72, radius: 14),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(destination.name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(destination.tagline,
                        style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text(destination.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              FavouriteButton(id: destination.id),
            ],
          ),
        ),
      ),
    );
  }
}

/// Row card for a tourist place.
class PlaceTile extends StatelessWidget {
  final Place place;
  final VoidCallback? onTap;
  final String? subtitle;

  const PlaceTile({super.key, required this.place, this.onTap, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        onTap: onTap ?? () => AppNav.openMap(context, place: place),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              NetImage(url: place.imageUrl, width: 72, height: 72, radius: 14),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(subtitle ?? place.category,
                        style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text(place.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              FavouriteButton(id: place.id),
            ],
          ),
        ),
      ),
    );
  }
}
