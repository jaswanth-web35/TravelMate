import 'package:geolocator/geolocator.dart';

class LocationResult {
  final Position? position;
  final String? error;
  const LocationResult({this.position, this.error});
}

/// Asks for location permission when needed and returns the current position.
class LocationService {
  static Future<LocationResult> getCurrent() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return const LocationResult(
            error: 'Location is turned off. Please turn on GPS / location services.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult(
            error: 'Location permission was denied.');
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
            error:
                'Location permission is blocked. Please allow it in the device settings.');
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationResult(position: pos);
    } catch (_) {
      return const LocationResult(
          error: 'Could not get your location. Please try again.');
    }
  }
}
