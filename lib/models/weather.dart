
class Weather {
  final String city;
  final double temperature;
  final int humidity;
  final String description;
  final double windSpeed;

  Weather({
    required this.city,
    required this.temperature,
    required this.humidity,
    required this.description,
    required this.windSpeed,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final values = json['data']['values'];
    final location = json['location'];

    return Weather(
      city: location['name'] ?? '',
      temperature: (values['temperature'] as num).toDouble(),
      humidity: (values['humidity'] as num).round(),
      description: 'Код погоды: ${values['weatherCode']}',
      windSpeed: (values['windSpeed'] as num).toDouble(),
    );
  }
}
