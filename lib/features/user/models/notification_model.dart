// Represents one notification for a user
// Stored in Firestore 'notifications' collection

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;       // 'booking', 'payment', 'reminder', 'general'
  final bool isRead;
  final String? bookingId; // optional — links to a booking
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    this.bookingId,
    required this.createdAt,
  });

  // Emoji based on type — shown in notification list
  String get typeEmoji {
    switch (type) {
      case 'booking':
        return '📅';
      case 'payment':
        return '💰';
      case 'reminder':
        return '⏰';
      case 'offer':
        return '🎉';
      default:
        return '🔔';
    }
  }

  // Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'isRead': isRead,
      'bookingId': bookingId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Convert Firestore map to NotificationModel
  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      type: map['type'] ?? 'general',
      isRead: map['isRead'] ?? false,
      bookingId: map['bookingId'],
      createdAt: DateTime.parse(
        map['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  // Create a copy with isRead set to true
  NotificationModel copyWithRead() {
    return NotificationModel(
      id: id,
      userId: userId,
      title: title,
      body: body,
      type: type,
      isRead: true,
      bookingId: bookingId,
      createdAt: createdAt,
    );
  }
}