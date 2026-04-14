import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherData {
  final double temperature;
  final double windspeed;
  final int weathercode;

  WeatherData({
    required this.temperature,
    required this.windspeed,
    required this.weathercode,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'];
    return WeatherData(
      temperature: current['temperature'].toDouble(),
      windspeed: current['windspeed'].toDouble(),
      weathercode: current['weathercode'],
    );
  }

  String get weatherDescription {
    switch (weathercode) {
      case 0:
        return 'Clear sky';
      case 1:
      case 2:
      case 3:
        return 'Partly cloudy';
      case 45:
      case 48:
        return 'Foggy';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rainy';
      case 80:
      case 81:
      case 82:
        return 'Rain showers';
      case 95:
        return 'Thunderstorm';
      default:
        return 'Unknown';
    }
  }

  String get weatherEmoji {
    switch (weathercode) {
      case 0:
        return '☀️';
      case 1:
      case 2:
      case 3:
        return '⛅';
      case 45:
      case 48:
        return '🌫️';
      case 51:
      case 53:
      case 55:
        return '🌦️';
      case 61:
      case 63:
      case 65:
        return '🌧️';
      case 80:
      case 81:
      case 82:
        return '🌧️';
      case 95:
        return '⛈️';
      default:
        return '🌡️';
    }
  }
}

class ApiService {
  // Coordinates for Indang, Cavite, Philippines
  static const String _baseUrl =
      'https://api.open-meteo.com/v1/forecast?latitude=14.14&longitude=120.97&current_weather=true';

  Future<WeatherData> getWeather() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return WeatherData.fromJson(json);
      } else {
        throw 'Failed to load weather data.';
      }
    } catch (e) {
      throw 'Network error: $e';
    }
  }
}