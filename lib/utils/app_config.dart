/// Simple settings for the whole app.
class AppConfig {
  static const String appName = 'TravelMate';
  static const String tagline = 'Smart Travel Planner';
  static const String version = '1.0.0';

  /// Used when we call free web services (OpenStreetMap, Overpass).
  static const String userAgent = 'com.travelmate.app';

  /// Google Maps on Android needs a free API key from Google Cloud.
  /// 1. Leave this FALSE  -> the Android app uses OpenStreetMap (works at once, no key).
  /// 2. Add your key in AndroidManifest.xml, then change this to TRUE
  ///    -> the Android app uses real Google Maps.
  /// Windows ALWAYS uses OpenStreetMap (Google Maps does not support Windows).
  static const bool useGoogleMapsOnAndroid = false;
}
