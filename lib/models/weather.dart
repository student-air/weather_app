class Weather {
  final String cityName;
  final double temperature;
  final String description;
  final int humidity;
  final double windSpeed;
  final String iconCode;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.iconCode,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final cityName = json['name'] as String;
    final main = json['main'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>;
    final weatherList = json['weather'] as List<dynamic>;
    final weather = weatherList.isNotEmpty ? weatherList[0] : null;

    return Weather(
      cityName: cityName,
      temperature: (main['temp'] as num).toDouble(),
      description: weather != null ? (weather['description'] as String) : '',
      humidity: (main['humidity'] as num).toInt(),
      windSpeed: wind.containsKey('speed')
          ? (wind['speed'] as num).toDouble()
          : 0.0,
      iconCode: weather != null ? (weather['icon'] as String) : '',
    );
  }
}
