import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/weather.dart';

class ApiService {
  static const String _apiKey = '8bdc4c8e6d951787032bb5b3634908a7';

  Future<Weather> getWeather(
    double latitude,
    double longitude,
  ) async {
    final url = Uri.https(
      'api.openweathermap.org',
      '/data/2.5/weather',
      {
        'lat': latitude.toString(),
        'lon': longitude.toString(),
        'units': 'metric',
        'lang': 'ru',
        'appid': _apiKey,
      },
    );

    final response = await http.get(url).timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Weather(
        city: data['name'] ?? 'Неизвестное место',
        temperature: (data['main']['temp'] as num).toDouble(),
        humidity: (data['main']['humidity'] as num).round(),
        description: data['weather'][0]['description'] ?? '',
        windSpeed: (data['wind']['speed'] as num).toDouble(),
      );
    } else {
      throw Exception(
        data['message'] ?? 'Ошибка получения погоды',
      );
    }
  }
}