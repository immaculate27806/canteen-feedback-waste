import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item.dart';
import '../models/rating.dart';
import '../models/waste_log.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String?> fetchRole(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return doc.data()?['role'] as String?;
  }

  Future<void> postMenuItem(MenuItem item) async {
    await _db.collection('menu_items').add(item.toMap());
  }

  Future<List<MenuItem>> fetchTodayMenu() async {
    final today = DateTime.now();
    final midnight = DateTime(today.year, today.month, today.day);
    final snap = await _db
        .collection('menu_items')
        .where('date', isEqualTo: Timestamp.fromDate(midnight))
        .get();
    return snap.docs.map((d) => MenuItem.fromFirestore(d)).toList();
  }

  Future<void> submitRating(Rating rating) async {
    final docId = '${rating.studentUid}_${rating.menuItemId}';
    await _db.collection('ratings').doc(docId).set(rating.toMap());
  }

  Future<List<MenuItem>> fetchAllMenuItems() async {
    final snap = await _db.collection('menu_items').get();
    return snap.docs.map((d) => MenuItem.fromFirestore(d)).toList();
  }

  Future<Map<String, List<Rating>>> fetchAllRatingsGrouped() async {
    final snap = await _db.collection('ratings').get();
    final Map<String, List<Rating>> grouped = {};
    for (final doc in snap.docs) {
      final r = Rating.fromFirestore(doc);
      grouped.putIfAbsent(r.menuItemId, () => []).add(r);
    }
    return grouped;
  }

  Future<void> postWasteLog(WasteLog log) async {
    await _db.collection('waste_logs').add(log.toMap());
  }

  Future<List<WasteLog>> fetchWasteLogs() async {
    final snap = await _db
        .collection('waste_logs')
        .orderBy('date', descending: true)
        .get();
    return snap.docs.map((d) => WasteLog.fromFirestore(d)).toList();
  }

  Future<List<Rating>> fetchWeeklyRatings() async {
    final cutoff = DateTime.now().subtract(const Duration(days: 6));
    final snap = await _db
        .collection('ratings')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(cutoff))
        .get();
    return snap.docs.map((d) => Rating.fromFirestore(d)).toList();
  }

  Future<List<WasteLog>> fetchWeeklyWasteLogs() async {
    final cutoff = DateTime.now().subtract(const Duration(days: 6));
    final snap = await _db
        .collection('waste_logs')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(cutoff))
        .get();
    return snap.docs.map((d) => WasteLog.fromFirestore(d)).toList();
  }
}
