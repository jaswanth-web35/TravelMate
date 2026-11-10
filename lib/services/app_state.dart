import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/destinations_data.dart';
import '../models/destination.dart';
import '../models/trip.dart';
import '../models/user_profile.dart';

/// One global object that holds everything the user saves.
/// Screens listen to it, and it saves to the device storage automatically.
final AppState appState = AppState();

class AppState extends ChangeNotifier {
  static const _kFav = 'favourites';
  static const _kTrips = 'trips';
  static const _kProfile = 'profile';
  static const _kDark = 'dark_mode';
  static const _kFahrenheit = 'use_fahrenheit';
  static const _kBudget = 'budget';

  SharedPreferences? _prefs;

  final Set<String> _favourites = {};
  final List<Trip> _trips = [];
  UserProfile _profile = const UserProfile(
      name: 'Travel Lover', email: 'travellover@gmail.com');
  bool _darkMode = false;
  bool _useFahrenheit = false;
  Map<String, int> _budget = {
    'transport': 2000,
    'stay': 3000,
    'food': 1500,
    'other': 0,
  };

  // ---- getters ----
  UserProfile get profile => _profile;
  bool get darkMode => _darkMode;
  bool get useFahrenheit => _useFahrenheit;
  Map<String, int> get budget => Map<String, int>.from(_budget);
  List<Trip> get trips => List<Trip>.unmodifiable(_trips);

  bool isFavourite(String id) => _favourites.contains(id);
  int get favouriteCount => _favourites.length;

  List<Destination> get favouriteDestinations =>
      kDestinations.where((d) => _favourites.contains(d.id)).toList();

  List<Place> get favouritePlaces =>
      allPlaces.where((p) => _favourites.contains(p.id)).toList();

  Trip? tripById(String id) {
    for (final t in _trips) {
      if (t.id == id) return t;
    }
    return null;
  }

  String formatTemp(double celsius) => _useFahrenheit
      ? '${(celsius * 9 / 5 + 32).round()}°F'
      : '${celsius.round()}°C';

  // ---- loading ----
  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      _prefs = p;

      _favourites
        ..clear()
        ..addAll(p.getStringList(_kFav) ?? <String>[]);

      final tripsRaw = p.getString(_kTrips);
      _trips.clear();
      if (tripsRaw != null) {
        final list = jsonDecode(tripsRaw) as List;
        for (final e in list) {
          _trips.add(Trip.fromJson(Map<String, dynamic>.from(e as Map)));
        }
      }

      final profileRaw = p.getString(_kProfile);
      if (profileRaw != null) {
        _profile = UserProfile.fromJson(
            Map<String, dynamic>.from(jsonDecode(profileRaw) as Map));
      }

      _darkMode = p.getBool(_kDark) ?? false;
      _useFahrenheit = p.getBool(_kFahrenheit) ?? false;

      final budgetRaw = p.getString(_kBudget);
      if (budgetRaw != null) {
        final m = Map<String, dynamic>.from(jsonDecode(budgetRaw) as Map);
        _budget = {
          for (final e in m.entries) e.key: (e.value as num).toInt(),
        };
      }
    } catch (e) {
      debugPrint('Could not load saved data: $e');
    }
  }

  // ---- favourites ----
  void toggleFavourite(String id) {
    if (!_favourites.remove(id)) _favourites.add(id);
    _prefs?.setStringList(_kFav, _favourites.toList());
    notifyListeners();
  }

  // ---- trips ----
  void saveTrip(Trip trip) {
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index >= 0) {
      _trips[index] = trip;
    } else {
      _trips.insert(0, trip);
    }
    _saveTrips();
    notifyListeners();
  }

  void deleteTrip(String id) {
    _trips.removeWhere((t) => t.id == id);
    _saveTrips();
    notifyListeners();
  }

  void _saveTrips() {
    _prefs?.setString(
        _kTrips, jsonEncode(_trips.map((t) => t.toJson()).toList()));
  }

  // ---- profile & settings ----
  void updateProfile(UserProfile profile) {
    _profile = profile;
    _prefs?.setString(_kProfile, jsonEncode(profile.toJson()));
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _darkMode = value;
    _prefs?.setBool(_kDark, value);
    notifyListeners();
  }

  void setFahrenheit(bool value) {
    _useFahrenheit = value;
    _prefs?.setBool(_kFahrenheit, value);
    notifyListeners();
  }

  void saveBudget(Map<String, int> values) {
    _budget = Map<String, int>.from(values);
    _prefs?.setString(_kBudget, jsonEncode(_budget));
    notifyListeners();
  }

  Future<void> clearAll() async {
    _favourites.clear();
    _trips.clear();
    _profile = const UserProfile(
        name: 'Travel Lover', email: 'travellover@gmail.com');
    _budget = {'transport': 2000, 'stay': 3000, 'food': 1500, 'other': 0};
    await _prefs?.remove(_kFav);
    await _prefs?.remove(_kTrips);
    await _prefs?.remove(_kProfile);
    await _prefs?.remove(_kBudget);
    notifyListeners();
  }
}
