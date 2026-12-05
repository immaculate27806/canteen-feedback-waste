import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../models/rating.dart';
import '../services/firestore_service.dart';

class RatingScreen extends StatefulWidget {
  final MenuItem item;
  final String studentUid;
  const RatingScreen({super.key, required this.item, required this.studentUid});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  final _commentController = TextEditingController();
  final _firestoreService = FirestoreService();
  int? _selectedStars;
  bool _isSaving = false;
  bool _saved = false;
  String _error = '';

  Future<void> _submit() async {
    if (_selectedStars == null) {
      setState(() => _error = 'Please select a star rating.');
      return;
    }
    setState(() { _isSaving = true; _error = ''; });
    try {
      final rating = Rating(
        menuItemId: widget.item.id,
        studentUid: widget.studentUid,
        stars: _selectedStars!,
        comment: _commentController.text.trim(),
      );
      await _firestoreService.submitRating(rating);
      setState(() { _saved = true; _isSaving = false; });
    } catch (e) {
      setState(() { _error = 'Save failed. Try again.'; _isSaving = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Rate: ${widget.item.name}'), backgroundColor: Colors.green, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _saved
            ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.check_circle, color: Colors.green, size: 80),
                SizedBox(height: 16),
                Text('Thank you for your feedback!', style: TextStyle(fontSize: 18)),
              ]))
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.item.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(widget.item.description, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 24),
                const Text('Your Rating:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(5, (i) => IconButton(
                    icon: Icon(
                      i < (_selectedStars ?? 0) ? Icons.star : Icons.star_border,
                      color: Colors.amber, size: 36,
                    ),
                    onPressed: () => setState(() => _selectedStars = i + 1),
                  )),
                ),
                if (_error.isNotEmpty) Text(_error, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 16),
                TextField(
                  controller: _commentController,
                  decoration: const InputDecoration(labelText: 'Comment (optional)', border: OutlineInputBorder()),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _submit,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: _isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Submit Rating', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ]),
      ),
    );
  }
}
