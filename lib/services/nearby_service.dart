import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/destination.dart';
import '../utils/app_config.dart';
import '../utils/geo.dart';

enum NearbyCategory { hotels, restaurants, attractions }

class NearbyException implements Exception {
  final String message;
  NearbyException(this.message);
  @override
  String toString() => message;
}

class NearbyPlace {
  final String name;
  final double lat;
  final double lng;
  final double distanceKm;
  final String? detail;
  const NearbyPlace({
    required this.name,
    required this.lat,
    required this.lng,
    required this.distanceKm,
    this.detail,
  });
}

/// Real nearby places from OpenStreetMap (Overpass API, free, no key).
/// If the internet fails, the screen can show clearly-labelled DEMO data.
class NearbyService {
  static const _endpoint = 'https://overpass-api.de/api/interpreter';

  static String _filter(NearbyCategory c) {
    switch (c) {
      case NearbyCategory.hotels:
        return '["tourism"~"hotel|guest_house|hostel|resort"]';
      case NearbyCategory.restaurants:
        return '["amenity"~"restaurant|cafe|fast_food"]';
      case NearbyCategory.attractions:
        return '["tourism"~"attraction|museum|viewpoint|zoo|theme_park|gallery"]';
    }
  }

  static Future<List<NearbyPlace>> fetch(
      double lat, double lng, NearbyCategory category) async {
    final filter = _filter(category);
    final query =
        '[out:json][timeout:20];nwr$filter["name"](around:4000,$lat,$lng);out center 60;';

    http.Response res;
    try {
      res = await http
          .post(
            Uri.parse(_endpoint),
            headers: {'User-Agent': AppConfig.userAgent},
            body: {'data': query},
          )
          .timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw NearbyException('The server took too long. Please try again.');
    } catch (_) {
      throw NearbyException('No internet connection. Please try again.');
    }

    if (res.statusCode != 200) {
      throw NearbyException(
          'The places server is busy right now (error ${res.statusCode}). Try again in a moment.');
    }

    try {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final elements = (data['elements'] as List?) ?? [];
      final seen = <String>{};
      final results = <NearbyPlace>[];

      for (final e in elements) {
        final m = e as Map<String, dynamic>;
        final tags = (m['tags'] as Map?) ?? {};
        final name = tags['name']?.toString().trim();
        if (name == null || name.isEmpty || !seen.add(name)) continue;

        double? pLat;
        double? pLng;
        if (m['lat'] is num) {
          pLat = (m['lat'] as num).toDouble();
          pLng = (m['lon'] as num).toDouble();
        } else if (m['center'] is Map) {
          final c = m['center'] as Map;
          pLat = (c['lat'] as num).toDouble();
          pLng = (c['lon'] as num).toDouble();
        }
        if (pLat == null || pLng == null) continue;

        String? detail = tags['cuisine']?.toString() ?? tags['tourism']?.toString();
        if (detail != null) detail = detail.replaceAll('_', ' ');

        results.add(NearbyPlace(
          name: name,
          lat: pLat,
          lng: pLng,
          distanceKm: haversineKm(lat, lng, pLat, pLng),
          detail: detail,
        ));
      }

      results.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      return results.take(25).toList();
    } catch (_) {
      throw NearbyException('We received unexpected data from the server.');
    }
  }

  /// Sample data used ONLY when the user chooses "Show demo data".
  /// Attractions are the real places stored in the app; hotels and
  /// restaurants are made-up sample names and are labelled as DEMO on screen.
  static List<NearbyPlace> demo(Destination d, NearbyCategory category) {
    if (category == NearbyCategory.attractions) {
      final list = d.places
          .map((p) => NearbyPlace(
                name: p.name,
                lat: p.lat,
                lng: p.lng,
                distanceKm: haversineKm(d.lat, d.lng, p.lat, p.lng),
                detail: p.category,
              ))
          .toList();
      list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      return list;
    }
    final isHotel = category == NearbyCategory.hotels;
    const offsets = [0.004, 0.009, 0.014, 0.02];
    return [
      for (var i = 0; i < offsets.length; i++)
        NearbyPlace(
          name: isHotel
              ? 'Sample Hotel ${i + 1} (demo)'
              : 'Sample Restaurant ${i + 1} (demo)',
          lat: d.lat + offsets[i],
          lng: d.lng + offsets[i],
          distanceKm:
              haversineKm(d.lat, d.lng, d.lat + offsets[i], d.lng + offsets[i]),
          detail: 'Demo data',
        ),
    ];
  }
}
