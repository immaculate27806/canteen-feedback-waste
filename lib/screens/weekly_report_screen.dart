import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/rating.dart';

class WeeklyReportScreen extends StatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  final _firestoreService = FirestoreService();
  List<MapEntry<String, double>> _popularMeals = [];
  List<MapEntry<String, double>> _poorMeals = [];
  List<MapEntry<String, double>> _wasteByDish = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  double _avg(List<Rating> ratings) {
    if (ratings.isEmpty) return 0;
    return ratings.fold(0, (a, r) => a + r.stars) / ratings.length;
  }

  Future<void> _loadReport() async {
    setState(() => _isLoading = true);
    try {
      final ratings = await _firestoreService.fetchWeeklyRatings();
      final wasteLogs = await _firestoreService.fetchWeeklyWasteLogs();

      // Group ratings by menuItemId
      final Map<String, List<Rating>> grouped = {};
      for (final r in ratings) {
        grouped.putIfAbsent(r.menuItemId, () => []).add(r);
      }

      // Compute averages
      final averages = grouped.map((id, list) => MapEntry(id, _avg(list)));
      final counts = grouped.map((id, list) => MapEntry(id, list.length));

      // Popular: top 3 by avg desc
      final sorted = averages.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      final popular = sorted.take(3).toList();

      // Poor: items with >= 5 ratings, sorted asc
      final poor = averages.entries
          .where((e) => (counts[e.key] ?? 0) >= 5)
          .toList()
        ..sort((a, b) => a.value.compareTo(b.value));
      final poorTop = poor.take(3).toList();

      // Aggregate waste
      final Map<String, double> wasteMap = {};
      for (final log in wasteLogs) {
        wasteMap[log.dishName] = (wasteMap[log.dishName] ?? 0) + log.kilograms;
      }
      final wasteList = wasteMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

      setState(() {
        _popularMeals = popular;
        _poorMeals = poorTop;
        _wasteByDish = wasteList;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Widget _section(String title, List<MapEntry<String, double>> items, Color color, String emptyMsg) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ),
      if (items.isEmpty)
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(emptyMsg, style: const TextStyle(color: Colors.grey)))
      else
        ...items.asMap().entries.map((e) => ListTile(
              leading: CircleAvatar(backgroundColor: color, child: Text('${e.key + 1}', style: const TextStyle(color: Colors.white))),
              title: Text(e.value.key),
              trailing: Text('${e.value.value.toStringAsFixed(1)} ?', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            )),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Report'), backgroundColor: Colors.green, foregroundColor: Colors.white,
          actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loadReport)]),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _section('?? Popular Meals', _popularMeals, Colors.green, 'Not enough data yet.'),
                const Divider(),
                _section('?? Poor-Rated Meals', _poorMeals, Colors.red, 'No meals with 5+ ratings yet.'),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: const Text('??? Waste by Dish', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange)),
                ),
                if (_wasteByDish.isEmpty)
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('No waste data this week.', style: TextStyle(color: Colors.grey)))
                else
                  ..._wasteByDish.map((e) => ListTile(
                        leading: const Icon(Icons.delete_outline, color: Colors.orange),
                        title: Text(e.key),
                        trailing: Text('${e.value.toStringAsFixed(1)} kg', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                      )),
                const SizedBox(height: 20),
              ]),
            ),
    );
  }
}

