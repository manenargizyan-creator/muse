import 'package:cloud_firestore/cloud_firestore.dart';

class Story {
  final String id;
  final String userId;
  final String userName;
  final String? userPhotoUrl;
  final String imageUrl;
  final DateTime createdAt;
  final DateTime expiresAt;

  const Story({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.imageUrl,
    required this.createdAt,
    required this.expiresAt,
  });

  /// Ստուգում է՝ Story-ն դեռ ակտիվ է, թե ոչ։
  bool get isActive {
    return DateTime.now().isBefore(expiresAt);
  }

  /// Story-ի մնացած ժամանակը։
  Duration get remainingTime {
    final difference = expiresAt.difference(DateTime.now());

    if (difference.isNegative) {
      return Duration.zero;
    }

    return difference;
  }

  /// Firestore-ից ստացված տվյալները դարձնում է Story։
  factory Story.fromFirestore(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data()!;

    return Story(
      id: document.id,
      userId: data['userId'] as String,
      userName: data['userName'] as String,
      userPhotoUrl: data['userPhotoUrl'] as String?,
      imageUrl: data['imageUrl'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
    );
  }

  /// Story-ն դարձնում է Firestore-ում պահվող տվյալներ։
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiresAt': Timestamp.fromDate(expiresAt),
    };
  }
}
