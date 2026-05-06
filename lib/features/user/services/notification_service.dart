import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─────────────────────────────────────────
  // CREATE A NOTIFICATION
  // Called automatically when bookings are confirmed etc.
  // ─────────────────────────────────────────
  Future<void> createNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
    String? bookingId,
  }) async {
    try {
      final DocumentReference docRef =
      _firestore.collection('notifications').doc();

      final notification = NotificationModel(
        id: docRef.id,
        userId: userId,
        title: title,
        body: body,
        type: type,
        isRead: false,
        bookingId: bookingId,
        createdAt: DateTime.now(),
      );

      await docRef.set(notification.toMap());
    } catch (e) {
      // Silently fail — notifications are not critical
    }
  }

  // ─────────────────────────────────────────
  // GET ALL NOTIFICATIONS FOR A USER
  // ─────────────────────────────────────────
  Future<List<NotificationModel>> getUserNotifications(
      String userId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(50) // Only last 50 notifications
          .get();

      return snapshot.docs
          .map((doc) => NotificationModel.fromMap(
          doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // ─────────────────────────────────────────
  // MARK ONE NOTIFICATION AS READ
  // ─────────────────────────────────────────
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      // Silent fail
    }
  }

  // ─────────────────────────────────────────
  // MARK ALL AS READ FOR A USER
  // ─────────────────────────────────────────
  Future<void> markAllAsRead(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      // Use a batch write — much faster than updating one by one
      final WriteBatch batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      // Silent fail
    }
  }

  // ─────────────────────────────────────────
  // COUNT UNREAD NOTIFICATIONS
  // Used to show the red badge on the bell icon
  // ─────────────────────────────────────────
  Future<int> getUnreadCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // ─────────────────────────────────────────
  // SEND BOOKING NOTIFICATIONS
  // Call this after a booking is confirmed
  // ─────────────────────────────────────────
  Future<void> sendBookingConfirmedNotification({
    required String userId,
    required String ownerId,
    required String groundName,
    required String date,
    required String timeSlot,
    required String bookingId,
  }) async {
    // Notify the player
    await createNotification(
      userId: userId,
      title: 'Booking Confirmed! ✅',
      body:
      'Your booking at $groundName on $date ($timeSlot) is confirmed.',
      type: 'booking',
      bookingId: bookingId,
    );

    // Notify the ground owner
    await createNotification(
      userId: ownerId,
      title: 'New Booking Received! 🎉',
      body:
      'A new booking has been made at $groundName for $date ($timeSlot).',
      type: 'booking',
      bookingId: bookingId,
    );
  }

  // ─────────────────────────────────────────
  // SEND CANCELLATION NOTIFICATION
  // ─────────────────────────────────────────
  Future<void> sendCancellationNotification({
    required String userId,
    required String ownerId,
    required String groundName,
    required String bookingId,
  }) async {
    await createNotification(
      userId: userId,
      title: 'Booking Cancelled',
      body: 'Your booking at $groundName has been cancelled.',
      type: 'booking',
      bookingId: bookingId,
    );

    await createNotification(
      userId: ownerId,
      title: 'Booking Cancelled',
      body: 'A booking at $groundName has been cancelled.',
      type: 'booking',
      bookingId: bookingId,
    );
  }
}