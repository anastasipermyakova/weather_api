import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:url_launcher/url_launcher.dart';

class HumidityScreen extends StatefulWidget {
  const HumidityScreen({super.key});

  @override
  State<HumidityScreen> createState() => _HumidityScreenState();
}

class _HumidityScreenState extends State<HumidityScreen> {
  final TextEditingController _controller = TextEditingController();

  String? _result;
  String? _recommendation;

  void calculateHumidity() {
    final humidity = int.tryParse(_controller.text);

    if (humidity == null || humidity < 0 || humidity > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введите влажность от 0 до 100%'),
        ),
      );
      return;
    }

    String result;
    String recommendation;

    if (humidity < 30) {
      result = 'Низкая влажность';
      recommendation = 'Рекомендуется увлажнить воздух.';
    } else if (humidity <= 60) {
      result = 'Комфортная влажность';
      recommendation = 'Уровень влажности находится в норме.';
    } else {
      result = 'Высокая влажность';
      recommendation = 'Рекомендуется проветрить помещение.';
    }

    setState(() {
      _result = result;
      _recommendation = recommendation;
    });

    Hive.box('humidityHistory').add({
      'humidity': humidity,
      'result': result,
      'date': DateTime.now().toString(),
    });
  }

  void showHistory() {
    final history = Hive.box('humidityHistory');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('История расчётов'),
          content: SizedBox(
            width: double.maxFinite,
            child: history.isEmpty
                ? const Text('История пока пуста')
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final item = history.getAt(
                        history.length - 1 - index,
                      );

                      return ListTile(
                        leading: const Icon(
                          Icons.water_drop,
                          color: Colors.blue,
                        ),
                        title: Text('${item['humidity']}%'),
                        subtitle: Text(item['result']),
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
                setState(() {});
              },
              child: const Text('Очистить'),
            ),
          ],
        );
      },
    );
  }

  Future<void> openArticle() async {
    final url = Uri.parse(
      'https://ru.wikipedia.org/wiki/%D0%92%D0%BB%D0%B0%D0%B6%D0%BD%D0%BE%D1%81%D1%82%D1%8C',
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось открыть статью')),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Калькулятор влажности'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: showHistory,
            icon: const Icon(Icons.history),
            tooltip: 'История расчётов',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.water_drop,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 20),
            const Text(
              'Оценка комфортности влажности',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Введите влажность (%)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.percent),
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: calculateHumidity,
                child: const Text('Рассчитать'),
              ),
            ),
            const SizedBox(height: 12),
            // Кнопка доп. функции по лабе
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: openArticle,
                icon: const Icon(Icons.article_outlined),
                label: const Text('Статья о влиянии влажности'),
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 25),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        _result!,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _recommendation!,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}