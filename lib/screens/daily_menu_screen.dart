import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/menu_item.dart';
import 'rating_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DailyMenuScreen extends StatefulWidget {
  final String role;
  const DailyMenuScreen({super.key, required this.role});

  @override
  State<DailyMenuScreen> createState() => _DailyMenuScreenState();
}

class _DailyMenuScreenState extends State<DailyMenuScreen> {
  final _firestoreService = FirestoreService();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  List<MenuItem> _menuItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    setState(() => _isLoading = true);
    try {
      final items = await _firestoreService.fetchTodayMenu();
      setState(() { _menuItems = items; _isLoading = false; });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load: $e')));
    }
  }

  Future<void> _postMeal() async {
    if (_nameController.text.trim().isEmpty) return;
    try {
      final item = MenuItem(
        id: '',
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        date: DateTime.now(),
      );
      await _firestoreService.postMenuItem(item);
      _nameController.clear();
      _descController.clear();
      await _loadMenu();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Meal posted!')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Widget _buildAddForm() {
    if (widget.role == 'student') return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          const Text('Add Today\'s Meal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Meal Name', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          TextField(controller: _descController, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: _postMeal, child: const Text('Post Meal')),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Today\'s Menu'), backgroundColor: Colors.green, foregroundColor: Colors.white),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              _buildAddForm(),
              Expanded(
                child: _menuItems.isEmpty
                    ? const Center(child: Text('No meals posted for today.'))
                    : ListView.builder(
                        itemCount: _menuItems.length,
                        itemBuilder: (context, i) {
                          final item = _menuItems[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            child: ListTile(
                              leading: const Icon(Icons.food_bank, color: Colors.green),
                              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(item.description),
                              trailing: widget.role == 'student'
                                  ? ElevatedButton(
                                      onPressed: () => Navigator.push(context, MaterialPageRoute(
                                          builder: (_) => RatingScreen(item: item, studentUid: uid))),
                                      child: const Text('Rate'),
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
              ),
            ]),
    );
  }
}
