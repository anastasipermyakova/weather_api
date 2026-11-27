
import 'package:flutter/material.dart';

class DeveloperScreen extends StatelessWidget {
  const DeveloperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('О разработчике'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 50,
                    child: Icon(
                      Icons.person,
                      size: 60,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Информация о разработчике',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const ListTile(
                    leading: Icon(Icons.person_outline),
                    title: Text('ФИО'),
                    subtitle: Text('Пермякова Анастасия Романовна'),
                  ),
                  const ListTile(
                    leading: Icon(Icons.school_outlined),
                    title: Text('Учебная группа'),
                    subtitle: Text('ИСТУ-23'),
                  ),
                  const ListTile(
                    leading: Icon(Icons.email_outlined),
                    title: Text('Контакты'),
                    subtitle: Text('apermykova05@mail.ru'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
