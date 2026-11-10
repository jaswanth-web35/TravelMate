import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherException implements Exception {
  final String message;
  WeatherException(this.message);
  @override
  String toString() => message;
}

class DailyWeather {
  final DateTime date;
  final double maxTemp;
  final int code;
  const DailyWeather(
      {required this.date, required this.maxTemp, required this.code});
}

class WeatherData {
  final double temperature; // Celsius
  final int humidity;
  final double windKmh;
  final int code;
  final List<DailyWeather> daily;

  const WeatherData({
    required this.temperature,
    required this.humidity,
    required this.windKmh,
    required this.code,
    required this.daily,
  });

  String get description => WeatherService.describe(code);
  IconData get icon => WeatherService.iconFor(code);
}

/// Real weather from Open-Meteo (free, no API key needed).
class WeatherService {
  static Future<WeatherData> fetch(double lat, double lng) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toString(),
      'longitude': lng.toString(),
      'current': 'temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code',
      'daily': 'temperature_2m_max,weather_code',
      'timezone': 'auto',
      'forecast_days': '4',
    });

    http.Response res;
    try {
      res = await http.get(uri).timeout(const Duration(seconds: 12));
    } on TimeoutException {
      throw WeatherException(
          'The weather server took too long to answer. Please try again.');
    } catch (_) {
      throw WeatherException(
          'No internet connection. Please connect and try again.');
    }

    if (res.statusCode != 200) {
      throw WeatherException(
          'Weather service is not available right now (error ${res.statusCode}).');
    }

    try {
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final cur = json['current'] as Map<String, dynamic>;
      final daily = json['daily'] as Map<String, dynamic>;
      final times = daily['time'] as List;
      final maxes = daily['temperature_2m_max'] as List;
      final codes = daily['weather_code'] as List;

      final days = <DailyWeather>[];
      for (var i = 0; i < times.length; i++) {
        days.add(DailyWeather(
          date: DateTime.parse(times[i].toString()),
          maxTemp: (maxes[i] as num).toDouble(),
          code: (codes[i] as num).toInt(),
        ));
      }

      return WeatherData(
        temperature: (cur['temperature_2m'] as num).toDouble(),
        humidity: (cur['relative_humidity_2m'] as num).round(),
        windKmh: (cur['wind_speed_10m'] as num).toDouble(),
        code: (cur['weather_code'] as num).toInt(),
        daily: days,
      );
    } catch (_) {
      throw WeatherException('We received unexpected weather data.');
    }
  }

  static String describe(int code) {
    if (code == 0) return 'Clear sky';
    if (code == 1) return 'Mainly clear';
    if (code == 2) return 'Partly cloudy';
    if (code == 3) return 'Overcast';
    if (code == 45 || code == 48) return 'Foggy';
    if (code >= 51 && code <= 57) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain showers';
    if (code == 85 || code == 86) return 'Snow showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Unknown';
  }

  static IconData iconFor(int code) {
    if (code == 0 || code == 1) return Icons.wb_sunny;
    if (code == 2) return Icons.cloud_queue;
    if (code == 3) return Icons.cloud;
    if (code == 45 || code == 48) return Icons.blur_on;
    if (code >= 51 && code <= 57) return Icons.grain;
    if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) {
      return Icons.umbrella;
    }
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return Icons.ac_unit;
    }
    if (code >= 95) return Icons.thunderstorm;
    return Icons.cloud;
  }
}
