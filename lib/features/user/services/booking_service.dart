import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';
import 'notification_service.dart'; // 👈 Added import for notifications

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 👈 Added NotificationService instance
  final NotificationService _notificationService = NotificationService();

  // ─────────────────────────────────────────
  // CREATE A NEW BOOKING
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>> createBooking(BookingModel booking) async {
    try {
      // Check again if slot is still free (prevent double booking)
      final bool isSlotTaken = await _isSlotAlreadyBooked(
        groundId: booking.groundId,
        date: booking.bookingDate,
        startTime: booking.startTime,
      );

      if (isSlotTaken) {
        return {
          'success': false,
          'message': 'This slot was just booked by someone else. Please select another slot.',
        };
      }

      // Create a new Firestore document with auto ID
      final DocumentReference docRef =
      _firestore.collection('bookings').doc();

      // Update the booking with the generated ID
      final BookingModel bookingWithId = BookingModel(
        id: docRef.id,
        userId: booking.userId,
        userName: booking.userName,
        userPhone: booking.userPhone,
        groundId: booking.groundId,
        groundName: booking.groundName,
        groundArea: booking.groundArea,
        ownerId: booking.ownerId,
        bookingDate: booking.bookingDate,
        timeSlot: booking.timeSlot,
        startTime: booking.startTime,
        endTime: booking.endTime,
        durationHours: booking.durationHours,
        totalAmount: booking.totalAmount,
        status: BookingStatus.confirmed,
        paymentMethod: booking.paymentMethod,
        createdAt: DateTime.now(),
      );

      // Save to Firestore
      await docRef.set(bookingWithId.toMap());

      // ─────────────────────────────────────────
      // 👈 ADDED NOTIFICATION CALL HERE
      // ─────────────────────────────────────────
      // Send notification to both player and owner
      await _notificationService.sendBookingConfirmedNotification(
        userId: booking.userId,
        ownerId: booking.ownerId,
        groundName: booking.groundName,
        date: '${booking.bookingDate.day}/${booking.bookingDate.month}/${booking.bookingDate.year}',
        timeSlot: booking.timeSlot,
        bookingId: docRef.id,
      );

      return {
        'success': true,
        'bookingId': docRef.id,
        'booking': bookingWithId,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Booking failed. Please try again.',
      };
    }
  }

  // ─────────────────────────────────────────
  // GET ALL BOOKINGS FOR A USER
  // ─────────────────────────────────────────
  Future<List<BookingModel>> getUserBookings(String userId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('bookings')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return BookingModel.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // ─────────────────────────────────────────
  // CANCEL A BOOKING
  // ─────────────────────────────────────────
  Future<bool> cancelBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': BookingStatus.cancelled.name,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // ─────────────────────────────────────────
  // CHECK IF SLOT IS ALREADY BOOKED
  // Private helper to prevent double booking
  // ─────────────────────────────────────────
  Future<bool> _isSlotAlreadyBooked({
    required String groundId,
    required DateTime date,
    required String startTime,
  }) async {
    final String dateString =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    final QuerySnapshot snapshot = await _firestore
        .collection('bookings')
        .where('groundId', isEqualTo: groundId)
        .where('startTime', isEqualTo: startTime)
        .where('status', whereIn: ['pending', 'confirmed'])
        .get();

    // Filter by matching date
    final matchingBookings = snapshot.docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final bookingDate = DateTime.parse(data['bookingDate']);
      final bookingDateStr =
          '${bookingDate.year}-${bookingDate.month.toString().padLeft(2, '0')}-${bookingDate.day.toString().padLeft(2, '0')}';
      return bookingDateStr == dateString;
    }).toList();

    return matchingBookings.isNotEmpty;
  }
}