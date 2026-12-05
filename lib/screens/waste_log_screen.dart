import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/waste_log.dart';

class WasteLogScreen extends StatefulWidget {
  const WasteLogScreen({super.key});

  @override
  State<WasteLogScreen> createState() => _WasteLogScreenState();
}

class _WasteLogScreenState extends State<WasteLogScreen> {
  final _firestoreService = FirestoreService();
  final _dishController = TextEditingController();
  final _kgController = TextEditingController();
  List<WasteLog> _logs = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoading = true);
    try {
      final logs = await _firestoreService.fetchWasteLogs();
      setState(() { _logs = logs; _isLoading = false; });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _logWaste() async {
    final kg = double.tryParse(_kgController.text.trim()) ?? 0;
    if (kg <= 0) {
      setState(() => _errorMessage = 'Kilograms must be greater than zero.');
      return;
    }
    if (_dishController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please enter a dish name.');
      return;
    }
    setState(() => _errorMessage = '');
    try {
      final log = WasteLog(id: '', dishName: _dishController.text.trim(), date: DateTime.now(), kilograms: kg);
      await _firestoreService.postWasteLog(log);
      _dishController.clear();
      _kgController.clear();
      await _loadLogs();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Waste logged!')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Food Waste Log'), backgroundColor: Colors.green, foregroundColor: Colors.white),
      body: Column(children: [
        Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              const Text('Log Waste', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              TextField(controller: _dishController, decoration: const InputDecoration(labelText: 'Dish Name', border: OutlineInputBorder())),
              const SizedBox(height: 8),
              TextField(controller: _kgController, decoration: const InputDecoration(labelText: 'Kilograms wasted', border: OutlineInputBorder()),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true)),
              if (_errorMessage.isNotEmpty) Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(_errorMessage, style: const TextStyle(color: Colors.red)),
              ),
              const SizedBox(height: 8),
              ElevatedButton(onPressed: _logWaste, child: const Text('Log Waste')),
            ]),
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _logs.isEmpty
                  ? const Center(child: Text('No waste logs yet.'))
                  : ListView.builder(
                      itemCount: _logs.length,
                      itemBuilder: (context, i) {
                        final log = _logs[i];
                        return ListTile(
                          leading: const Icon(Icons.delete_outline, color: Colors.red),
                          title: Text(log.dishName),
                          subtitle: Text('${log.date.day}/${log.date.month}/${log.date.year}'),
                          trailing: Text('${log.kilograms} kg', style: const TextStyle(fontWeight: FontWeight.bold)),
                        );
                      },
                    ),
        ),
      ]),
    );
  }
}
