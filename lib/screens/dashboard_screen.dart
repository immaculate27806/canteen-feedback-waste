import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/menu_item.dart';
import '../models/rating.dart';
import '../utils/keyword_grouper.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _firestoreService = FirestoreService();
  List<MenuItem> _items = [];
  Map<String, List<Rating>> _ratingsMap = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final items = await _firestoreService.fetchAllMenuItems();
      final ratingsMap = await _firestoreService.fetchAllRatingsGrouped();
      setState(() { _items = items; _ratingsMap = ratingsMap; _isLoading = false; });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load: $e')));
    }
  }

  double _average(List<Rating> ratings) {
    if (ratings.isEmpty) return 0;
    final sum = ratings.fold(0, (acc, r) => acc + r.stars);
    return double.parse((sum / ratings.length).toStringAsFixed(1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kitchen Dashboard'), backgroundColor: Colors.green, foregroundColor: Colors.white,
          actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData)]),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('No meals found.'))
              : ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, i) {
                    final item = _items[i];
                    final ratings = _ratingsMap[item.id] ?? [];
                    final avg = _average(ratings);
                    final comments = ratings.map((r) => r.comment).where((c) => c.isNotEmpty).toList();
                    final keywords = KeywordGrouper.group(comments);
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(item.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Row(children: [
                            const Icon(Icons.star, color: Colors.amber, size: 18),
                            Text(' ${ratings.isEmpty ? "No ratings" : "$avg"} (${ratings.length} ratings)'),
                          ]),
                          const SizedBox(height: 8),
                          const Text('Top Keywords:', style: TextStyle(fontWeight: FontWeight.bold)),
                          if (keywords.isEmpty)
                            const Text('No feedback yet', style: TextStyle(color: Colors.grey))
                          else
                            Wrap(
                              spacing: 8,
                              children: keywords.map((e) => Chip(label: Text('${e.key} (${e.value})'))).toList(),
                            ),
                        ]),
                      ),
                    );
                  },
                ),
    );
  }
}
