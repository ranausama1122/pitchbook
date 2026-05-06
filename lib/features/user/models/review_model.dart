// Represents one review left by a player for a ground
// Stored in Firestore 'reviews' collection

class ReviewModel {
  final String id;
  final String groundId;
  final String userId;
  final String userName;
  final double rating;       // 1.0 to 5.0
  final String comment;
  final String? ownerReply;  // Ground owner can reply
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.groundId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    this.ownerReply,
    required this.createdAt,
  });

  // Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groundId': groundId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'ownerReply': ownerReply,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Convert Firestore map to ReviewModel
  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] ?? '',
      groundId: map['groundId'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      comment: map['comment'] ?? '',
      ownerReply: map['ownerReply'],
      createdAt: DateTime.parse(
        map['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}