import 'package:flutter/material.dart';

void main() {
  runApp(const SurgeProtectionApp());
}

class SurgeProtectionApp extends StatelessWidget {
  const SurgeProtectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Захист від перенапруг',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const VoltageMonitorScreen(),
    );
  }
}

// Клас для збереження даних про одне зчитування (Колекції)
class VoltageRecord {
  final double voltage;
  final String status;
  final DateTime time;

  VoltageRecord({required this.voltage, required this.status, required this.time});
}

// Головний екран (введення даних)
class VoltageMonitorScreen extends StatefulWidget {
  const VoltageMonitorScreen({super.key});

  @override
  State<VoltageMonitorScreen> createState() => _VoltageMonitorScreenState();
}

class _VoltageMonitorScreenState extends State<VoltageMonitorScreen> {
  final TextEditingController _voltageController = TextEditingController();

  String _statusMessage = 'Введіть значення напруги для перевірки';
  Color _statusColor = Colors.grey;

  // Наша колекція для збереження історії
  final List<VoltageRecord> _history = [];

  void _checkVoltage() {
    final String inputText = _voltageController.text;
    final double? currentVoltage = double.tryParse(inputText);

    if (currentVoltage == null) {
      setState(() {
        _statusMessage = 'Помилка: введіть коректне число!';
        _statusColor = Colors.red;
      });
      return;
    }

    setState(() {
      String currentStatus;
      if (currentVoltage >= 300) {
        currentStatus = 'КРИТИЧНА ПЕРЕНАПРУГА';
        _statusColor = Colors.red;
      } else if (currentVoltage > 250) {
        currentStatus = 'Перенапруга (Активовано обмежувач)';
        _statusColor = Colors.orange;
      } else if (currentVoltage < 190) {
        currentStatus = 'Знижена напруга';
        _statusColor = Colors.amber.shade700;
      } else {
        currentStatus = 'Напруга в нормі';
        _statusColor = Colors.green;
      }

      _statusMessage = '$currentStatus ($currentVoltage В)';

      // Додаємо запис в історію
      _history.insert(0, VoltageRecord(
          voltage: currentVoltage,
          status: currentStatus,
          time: DateTime.now()
      ));

      _voltageController.clear(); // Очищаємо поле після вводу
    });
  }

  // Функція для переходу на інший екран (Навігація)
  void _openHistoryScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoryScreen(history: _history),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Моніторинг мережі'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        actions: [
          // Кнопка в шапці для переходу до історії
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _openHistoryScreen,
            tooltip: 'Відкрити історію',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.electrical_services, size: 80, color: Colors.blueAccent),
            const SizedBox(height: 20),
            TextField(
              controller: _voltageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Поточна напруга (Вольти)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.bolt),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _checkVoltage,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('Записати показник'),
            ),
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _statusColor, width: 2),
              ),
              child: Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _statusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ДРУГИЙ ЕКРАН: Історія вимірювань
class HistoryScreen extends StatelessWidget {
  final List<VoltageRecord> history;

  // Отримуємо історію з першого екрана
  const HistoryScreen({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Історія стрибків'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      // ListView для виведення списку даних
      body: history.isEmpty
          ? const Center(child: Text('Історія порожня. Додайте вимірювання.'))
          : ListView.builder(
        itemCount: history.length,
        itemBuilder: (context, index) {
          final record = history[index];

          // Визначаємо іконку залежно від статусу
          IconData trailingIcon = Icons.check_circle;
          Color iconColor = Colors.green;
          if (record.voltage >= 300) {
            trailingIcon = Icons.warning;
            iconColor = Colors.red;
          } else if (record.voltage > 250) {
            trailingIcon = Icons.shield;
            iconColor = Colors.orange;
          } else if (record.voltage < 190) {
            trailingIcon = Icons.arrow_downward;
            iconColor = Colors.amber;
          }

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              leading: Text(
                  '${record.voltage} В',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
              ),
              title: Text(record.status),
              subtitle: Text('${record.time.hour}:${record.time.minute}:${record.time.second}'),
              trailing: Icon(trailingIcon, color: iconColor),
            ),
          );
        },
      ),
    );
  }
}