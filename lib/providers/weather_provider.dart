import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather.dart';
import 'selected_city_provider.dart';
import 'weather_repo_provider.dart';

// Watches selectedCityProvider, so it reloads automatically when the city changes.
final weatherProvider = FutureProvider<Weather>((ref) async {
  final city = ref.watch(selectedCityProvider);
  final repo = ref.watch(weatherRepoProvider);
  return repo.getWeather(city.latitude, city.longitude);
});
