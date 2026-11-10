import 'package:flutter/material.dart';

import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';

/// Heart button. Works for destinations and places (use their id).
class FavouriteButton extends StatelessWidget {
  final String id;
  final bool onImage; // true = white circle background (for use on photos)
  final double size;

  const FavouriteButton({
    super.key,
    required this.id,
    this.onImage = false,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final fav = appState.isFavourite(id);
        return Material(
          color: onImage ? Colors.white : Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              appState.toggleFavourite(id);
              showSnack(context,
                  fav ? 'Removed from favourites' : 'Added to favourites');
            },
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: Icon(
                fav ? Icons.favorite : Icons.favorite_border,
                color: fav ? AppColors.pink : Colors.grey,
                size: size,
              ),
            ),
          ),
        );
      },
    );
  }
}
