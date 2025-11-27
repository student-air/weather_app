import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/forecast_day.dart';
import '../utils/theme.dart';

class ForecastTile extends StatelessWidget {
  final ForecastDay day;

  const ForecastTile({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat.E().add_MMMd().format(
      day.date,
    ); // e.g., "Thu, Nov 20"
    final iconUrl = day.iconCode.isNotEmpty
        ? 'https://openweathermap.org/img/wn/${day.iconCode}@2x.png'
        : null;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: ListTile(
        leading: iconUrl != null
            ? Image.network(
                iconUrl,
                width: 48,
                height: 48,
                errorBuilder: (c, e, s) => const Icon(Icons.wb_cloudy),
              )
            : const Icon(Icons.wb_cloudy),
        title: Text(dateLabel),
        subtitle: Text(day.description),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.maxTemp.toStringAsFixed(1)}°C',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              '${day.minTemp.toStringAsFixed(1)}°C',
              style: TextStyle(color: AppColors.accent),
            ),
          ],
        ),
      ),
    );
  }
}
