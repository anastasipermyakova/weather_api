import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

import '../cubit/weather_cubit.dart';
import '../cubit/weather_state.dart';

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  void showWeatherHistory(BuildContext context) {
    final history = Hive.box('weatherHistory');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('История запросов погоды'),
          content: SizedBox(
            width: double.maxFinite,
            child: history.isEmpty
                ? const Text('История пока пуста')
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final item = history.getAt(history.length - 1 - index);

                      return ListTile(
                        leading: const Icon(Icons.cloud, color: Colors.blue),
                        title: Text(
                          '${item['city']} — ${item['temperature']}°C',
                        ),
                        subtitle: Text(item['description'] ?? ''),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Закрыть'),
            ),
            TextButton(
              onPressed: () {
                history.clear();
                Navigator.pop(context);
              },
              child: const Text('Очистить'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Погода'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => showWeatherHistory(context),
            icon: const Icon(Icons.history),
            tooltip: 'История запросов',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.read<WeatherCubit>().loadWeather();
                },
                icon: const Icon(Icons.my_location),
                label: const Text('Определить погоду по геолокации'),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: BlocBuilder<WeatherCubit, WeatherState>(
                builder: (context, state) {
                  if (state is WeatherLoadingState) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (state is WeatherErrorState) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 60,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            state.message,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () {
                              context.read<WeatherCubit>().loadWeather();
                            },
                            child: const Text('Повторить'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is WeatherLoadedState) {
                    final weather = state.weather;

                    return Card(
                      child: SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.wb_sunny,
                                size: 70,
                                color: Colors.orange,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                weather.city,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${weather.temperature.toStringAsFixed(1)} °C',
                                style: const TextStyle(fontSize: 38),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                weather.description,
                                style: const TextStyle(fontSize: 18),
                              ),
                              const Divider(height: 30),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  Column(
                                    children: [
                                      const Icon(
                                        Icons.water_drop,
                                        color: Colors.blue,
                                      ),
                                      const SizedBox(height: 5),
                                      Text('${weather.humidity}%'),
                                      const Text('Влажность'),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      const Icon(
                                        Icons.air,
                                        color: Colors.blueGrey,
                                      ),
                                      const SizedBox(height: 5),
                                      Text('${weather.windSpeed} м/с'),
                                      const Text('Ветер'),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return const Center(
                    child: Text('Нажмите кнопку для получения погоды'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}