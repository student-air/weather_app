import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';
import '../models/forecast_day.dart';
import '../utils/constants.dart';

class WeatherService {
  Future<Weather> fetchCurrentWeather(String city) async {
    final url = Uri.parse(
      '$kBaseWeatherUrl?q=$city&appid=$kOpenWeatherMapApiKey&units=metric',
    );
    final response = await http.get(url).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      return Weather.fromJson(data);
    } else {
      final data = json.decode(response.body) as Map<String, dynamic>?;
      final message = data != null && data.containsKey('message')
          ? data['message']
          : 'Failed to fetch weather';
      throw Exception(message);
    }
  }

  Future<List<ForecastDay>> fetch3DayForecast(String city) async {
    final url = Uri.parse(
      '$kBaseForecastUrl?q=$city&appid=$kOpenWeatherMapApiKey&units=metric',
    );
    final response = await http.get(url).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      final list = data['list'] as List<dynamic>;
      // Group by date string (YYYY-MM-DD) using dt_txt
      final Map<String, List<dynamic>> byDate = {};
      for (var item in list) {
        final dtTxt = item['dt_txt'] as String; // e.g., "2025-11-20 12:00:00"
        final dateStr = dtTxt.split(' ')[0]; // "2025-11-20"
        byDate.putIfAbsent(dateStr, () => []).add(item);
      }
      // Get first 4 unique dates (could include today). We need at least 3 days.
      final dates = byDate.keys.toList();
      if (dates.isEmpty) throw Exception('No forecast data available');

      // Build ForecastDay objects. Choose first 3 dates (or as many as available up to 3)
      final result = <ForecastDay>[];
      final count = dates.length >= 3 ? 3 : dates.length;
      for (int i = 0; i < count; i++) {
        final dateKey = dates[i];
        final dayItems = byDate[dateKey]!;
        double minTemp = double.infinity;
        double maxTemp = -double.infinity;
        final Map<String, int> descCount = {};
        final Map<String, String> iconByDesc = {};
        for (var entry in dayItems) {
          final main = entry['main'] as Map<String, dynamic>;
          final weatherList = entry['weather'] as List<dynamic>;
          final w = weatherList.isNotEmpty ? weatherList[0] : null;
          final temp = (main['temp'] as num).toDouble();
          if (temp < minTemp) minTemp = temp;
          if (temp > maxTemp) maxTemp = temp;
          if (w != null) {
            final desc = (w['description'] as String);
            final icon = (w['icon'] as String);
            descCount[desc] = (descCount[desc] ?? 0) + 1;
            // remember an icon for the description
            iconByDesc[desc] = icon;
          }
        }
        if (minTemp == double.infinity) minTemp = 0.0;
        if (maxTemp == -double.infinity) maxTemp = 0.0;
        // choose most frequent description
        String chosenDesc = '';
        int bestCount = -1;
        for (var e in descCount.entries) {
          if (e.value > bestCount) {
            bestCount = e.value;
            chosenDesc = e.key;
          }
        }
        final chosenIcon = chosenDesc != '' ? iconByDesc[chosenDesc] ?? '' : '';
        final dateParts = dateKey.split('-');
        final date = DateTime(
          int.parse(dateParts[0]),
          int.parse(dateParts[1]),
          int.parse(dateParts[2]),
        );
        result.add(
          ForecastDay(
            date: date,
            minTemp: minTemp,
            maxTemp: maxTemp,
            description: chosenDesc,
            iconCode: chosenIcon,
          ),
        );
      }
      return result;
    } else {
      final data = json.decode(response.body) as Map<String, dynamic>?;
      final message = data != null && data.containsKey('message')
          ? data['message']
          : 'Failed to fetch forecast';
      throw Exception(message);
    }
  }
}
