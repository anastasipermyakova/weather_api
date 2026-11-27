import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';

import '../requests/api.dart';
import '../models/weather.dart';
import 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  final ApiService _apiService = ApiService();

  WeatherCubit() : super(WeatherInitial());

  Future<void> loadWeather() async {
    emit(WeatherLoadingState());

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        emit(WeatherErrorState('Включите геолокацию'));
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        emit(WeatherErrorState('Нет разрешения на геолокацию'));
        return;
      }

      Position position = await Geolocator.getCurrentPosition();

      Weather weather = await _apiService.getWeather(
        position.latitude,
        position.longitude,
      );

      // Сохраняем запрос в историю
      Hive.box('weatherHistory').add({
        'city': weather.city,
        'temperature': weather.temperature,
        'humidity': weather.humidity,
        'windSpeed': weather.windSpeed,
        'description': weather.description,
        'date': DateTime.now().toString(),
      });

      emit(WeatherLoadedState(weather));
    } catch (e) {
      emit(WeatherErrorState(e.toString()));
    }
  }
}