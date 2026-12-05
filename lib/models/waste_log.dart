import 'package:cloud_firestore/cloud_firestore.dart';

class WasteLog {
  final String id;
  final String dishName;
  final DateTime date;
  final double kilograms;

  WasteLog({required this.id, required this.dishName, required this.date, required this.kilograms});

  factory WasteLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WasteLog(
      id: doc.id,
      dishName: data['dishName'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      kilograms: (data['kilograms'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dishName': dishName,
      'date': Timestamp.fromDate(DateTime(date.year, date.month, date.day)),
      'kilograms': kilograms,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
