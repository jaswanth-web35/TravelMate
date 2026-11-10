import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../models/trip.dart';
import '../screens/budget_screen.dart';
import '../screens/destination_detail_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/help_about_screens.dart';
import '../screens/map_screen.dart';
import '../screens/nearby_screen.dart';
import '../screens/search_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/trip_detail_screen.dart';
import '../screens/trip_editor_screen.dart';
import '../screens/weather_screen.dart';

/// One place for all "go to another screen" code.
class AppNav {
  /// Which bottom-bar tab is open: 0 Home, 1 Map, 2 Trips, 3 Favourites, 4 Profile.
  static final ValueNotifier<int> tab = ValueNotifier<int>(0);

  static Future<T?> push<T>(BuildContext context, Widget page) {
    return Navigator.of(context).push<T>(
      PageRouteBuilder<T>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.06, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  /// Go back to the main screen and select a bottom-bar tab.
  static void goToTab(BuildContext context, int index) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    tab.value = index;
  }

  static void openSearch(BuildContext context, {String query = ''}) {
    push<void>(context, SearchScreen(initialQuery: query));
  }

  static void openDestination(BuildContext context, Destination destination) {
    push<void>(context, DestinationDetailScreen(destination: destination));
  }

  static void openMap(
    BuildContext context, {
    Destination? destination,
    Place? place,
  }) {
    push<void>(
      context,
      MapScreen(destination: destination, place: place, showBack: true),
    );
  }

  static void openWeather(BuildContext context, {Destination? destination}) {
    push<void>(context, WeatherScreen(destination: destination));
  }

  static void openNearby(BuildContext context, {Destination? destination}) {
    push<void>(context, NearbyScreen(destination: destination));
  }

  static void openBudget(BuildContext context) {
    push<void>(context, const BudgetScreen());
  }

  static Future<bool?> openTripEditor(
    BuildContext context, {
    Trip? trip,
    String? destinationId,
  }) {
    return push<bool>(
      context,
      TripEditorScreen(trip: trip, destinationId: destinationId),
    );
  }

  static void openTripDetail(BuildContext context, Trip trip) {
    push<void>(context, TripDetailScreen(tripId: trip.id));
  }

  static void openEditProfile(BuildContext context) {
    push<void>(context, const EditProfileScreen());
  }

  static void openSettings(BuildContext context) {
    push<void>(context, const SettingsScreen());
  }

  static void openHelp(BuildContext context) {
    push<void>(context, const HelpScreen());
  }

  static void openAbout(BuildContext context) {
    push<void>(context, const AboutScreen());
  }
}
