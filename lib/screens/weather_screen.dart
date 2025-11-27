import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/weather_service.dart';
import '../models/weather.dart';
import '../models/forecast_day.dart';
import '../widgets/current_weather.dart';
import '../widgets/forecast_tile.dart';
import '../utils/theme.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _cityController = TextEditingController();
  final _weatherService = WeatherService();
  Weather? _currentWeather;
  List<ForecastDay>? _forecast;
  bool _loading = false;
  String? _error;
  static const String _kLastCityKey = 'last_city';

  @override
  void initState() {
    super.initState();
    _loadLastCityAndFetch();
  }

  Future<void> _loadLastCityAndFetch() async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getString(_kLastCityKey);
    if (last != null && last.isNotEmpty) {
      _cityController.text = last;
      await _fetchWeather(last);
    }
  }

  Future<void> _fetchWeather(String city) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final current = await _weatherService.fetchCurrentWeather(city);
      final forecast = await _weatherService.fetch3DayForecast(city);
      setState(() {
        _currentWeather = current;
        _forecast = forecast;
        _loading = false;
      });
      // store last city only if successful
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLastCityKey, city);
    } catch (e) {
      setState(() {
        _error = e.toString();
        _currentWeather = null;
        _forecast = null;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _onSearch() {
    final city = _cityController.text.trim();
    if (city.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a city name')));
      return;
    }
    _fetchWeather(city);
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _buildError(_error!);
    }
    if (_currentWeather == null) {
      return Center(
        child: Text(
          'Search for a city to see the weather',
          style: TextStyle(color: AppColors.secondaryText),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        if (_currentWeather != null) {
          await _fetchWeather(_currentWeather!.cityName);
        }
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            CurrentWeatherWidget(weather: _currentWeather!),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '3-Day Forecast',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (_forecast != null && _forecast!.isNotEmpty)
              Column(
                // reversed so tiles stack upward (older at top, newest at bottom)
                children: _forecast!.reversed
                    .map((d) => ForecastTile(day: d))
                    .toList(),
              )
            else
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Forecast not available',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.errorAccent),
            const SizedBox(height: 12),
            Text('Error', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.onBackground),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                final city = _cityController.text.trim();
                if (city.isNotEmpty) _fetchWeather(city);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather App')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _onSearch(),
                    decoration: const InputDecoration(
                      labelText: 'City name',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _onSearch,
                  child: const Text('Search'),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}
