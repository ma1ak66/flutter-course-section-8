import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../providers/selected_city_provider.dart';
import '../providers/weather_provider.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCity = ref.watch(selectedCityProvider);
    final weatherAsync = ref.watch(weatherProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Weather'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(weatherProvider),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final city in cities)
                  ChoiceChip(
                    label: Text(city.name),
                    selected: city.name == selectedCity.name,
                    onSelected: (_) => ref
                        .read(selectedCityProvider.notifier)
                        .selectCity(city),
                  ),
              ],
            ),
            Expanded(
              child: Center(
                child: weatherAsync.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (error, stack) => _ErrorView(
                    message: _friendlyMessage(error),
                    onRetry: () => ref.invalidate(weatherProvider),
                  ),
                  data: (weather) => _WeatherView(
                    cityName: selectedCity.name,
                    weather: weather,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _friendlyMessage(Object error) {
    if (error is DioException &&
        (error.type == DioExceptionType.connectionError ||
            error.type == DioExceptionType.connectionTimeout)) {
      return 'No internet connection. Please check your network.';
    }
    return 'Something went wrong while loading the weather.';
  }
}

class _WeatherView extends StatelessWidget {
  final String cityName;
  final Weather weather;

  const _WeatherView({required this.cityName, required this.weather});

  IconData get _icon {
    if (weather.temperature >= 30) return Icons.wb_sunny; // hot
    if (weather.temperature >= 18) return Icons.wb_cloudy; // mild
    return Icons.ac_unit; // cold
  }

  Color get _color {
    if (weather.temperature >= 30) return Colors.orange;
    if (weather.temperature >= 18) return Colors.blueGrey;
    return Colors.lightBlue;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(_icon, size: 80, color: _color),
        const SizedBox(height: 16),
        Text(cityName, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          '${weather.temperature.toStringAsFixed(1)} °C',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Wind: ${weather.windSpeed.toStringAsFixed(1)} km/h',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red, fontSize: 16),
        ),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    );
  }
}
