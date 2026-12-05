import 'package:cloud_firestore/cloud_firestore.dart';

class Rating {
  final String menuItemId;
  final String studentUid;
  final int stars;
  final String comment;

  Rating({required this.menuItemId, required this.studentUid, required this.stars, required this.comment});

  factory Rating.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Rating(
      menuItemId: data['menuItemId'] ?? '',
      studentUid: data['studentUid'] ?? '',
      stars: data['stars'] ?? 0,
      comment: data['comment'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'menuItemId': menuItemId,
      'studentUid': studentUid,
      'stars': stars,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
