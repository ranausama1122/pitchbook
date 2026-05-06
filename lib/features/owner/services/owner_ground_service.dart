import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../user/models/ground_model.dart';
import '../../user/models/booking_model.dart';

class OwnerGroundService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─────────────────────────────────────────
  // GET ALL GROUNDS FOR THIS OWNER
  // FIX: Removed orderBy — it requires a composite index
  // We sort locally instead to avoid index errors
  // ─────────────────────────────────────────
  Future<List<GroundModel>> getOwnerGrounds(String ownerId) async {
    try {
      debugPrint('🔍 Fetching grounds for ownerId: $ownerId');

      final QuerySnapshot snapshot = await _firestore
          .collection('grounds')
          .where('ownerId', isEqualTo: ownerId)
          .get();

      final grounds = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        // FIX: Ensure the document id is included even if not in data
        if (!data.containsKey('id') || data['id'] == '') {
          data['id'] = doc.id;
        }
        return GroundModel.fromMap(data);
      }).toList();

      // Sort locally — newest first
      grounds.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      debugPrint('✅ Found ${grounds.length} grounds for owner');
      return grounds;

    } catch (e) {
      debugPrint('❌ getOwnerGrounds error: $e');
      return [];
    }
  }

  // ─────────────────────────────────────────
  // ADD A NEW GROUND
  // FIX: Ensure all required fields are set correctly
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>> addGround(GroundModel ground) async {
    try {
      debugPrint('📝 Adding ground: ${ground.name} for owner: ${ground.ownerId}');

      final DocumentReference docRef =
      _firestore.collection('grounds').doc();

      final Map<String, dynamic> groundData = {
        'id': docRef.id,
        'ownerId': ground.ownerId,
        'name': ground.name,
        'description': ground.description,
        'city': ground.city,
        'area': ground.area,
        'address': ground.address,
        'pricePerHour': ground.pricePerHour,
        'rating': 0.0,
        'totalReviews': 0,
        'groundType': ground.groundType,
        'facilities': ground.facilities,
        'imageUrls': ground.imageUrls,
        'openTime': ground.openTime,
        'closeTime': ground.closeTime,
        // FIX: Always set isActive to true explicitly
        'isActive': true,
        'createdAt': DateTime.now().toIso8601String(),
      };

      await docRef.set(groundData);

      // FIX: Verify save succeeded
      final saved = await docRef.get();
      if (!saved.exists) {
        debugPrint('❌ Ground was NOT saved');
        return {
          'success': false,
          'message': 'Failed to save ground. Please try again.',
        };
      }

      debugPrint('✅ Ground saved with id: ${docRef.id}');

      final GroundModel savedGround =
      GroundModel.fromMap(groundData);

      return {'success': true, 'ground': savedGround};
    } catch (e) {
      debugPrint('❌ addGround error: $e');
      return {
        'success': false,
        'message': 'Error: $e',
      };
    }
  }

  // ─────────────────────────────────────────
  // UPDATE GROUND
  // ─────────────────────────────────────────
  Future<bool> updateGround(
      String groundId, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection('grounds')
          .doc(groundId)
          .update(data);
      debugPrint('✅ Ground updated: $groundId');
      return true;
    } catch (e) {
      debugPrint('❌ updateGround error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────────
  // DELETE GROUND (soft delete)
  // ─────────────────────────────────────────
  Future<bool> deleteGround(String groundId) async {
    try {
      await _firestore
          .collection('grounds')
          .doc(groundId)
          .update({'isActive': false});
      return true;
    } catch (e) {
      debugPrint('❌ deleteGround error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────────
  // GET ALL BOOKINGS FOR OWNER
  // FIX: Removed orderBy to avoid index requirement
  // ─────────────────────────────────────────
  Future<List<BookingModel>> getOwnerBookings(String ownerId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('bookings')
          .where('ownerId', isEqualTo: ownerId)
          .get();

      final bookings = snapshot.docs.map((doc) {
        return BookingModel.fromMap(
            doc.data() as Map<String, dynamic>);
      }).toList();

      // Sort locally
      bookings.sort(
              (a, b) => b.createdAt.compareTo(a.createdAt));

      return bookings;
    } catch (e) {
      debugPrint('❌ getOwnerBookings error: $e');
      return [];
    }
  }

  // ─────────────────────────────────────────
  // ACCEPT BOOKING
  // ─────────────────────────────────────────
  Future<bool> acceptBooking(String bookingId) async {
    try {
      await _firestore
          .collection('bookings')
          .doc(bookingId)
          .update({'status': BookingStatus.confirmed.name});
      return true;
    } catch (e) {
      debugPrint('❌ acceptBooking error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────────
  // REJECT BOOKING
  // ─────────────────────────────────────────
  Future<bool> rejectBooking(String bookingId) async {
    try {
      await _firestore
          .collection('bookings')
          .doc(bookingId)
          .update({'status': BookingStatus.cancelled.name});
      return true;
    } catch (e) {
      debugPrint('❌ rejectBooking error: $e');
      return false;
    }
  }

  // ─────────────────────────────────────────
  // GET EARNINGS SUMMARY
  // ─────────────────────────────────────────
  Future<Map<String, dynamic>> getEarningsSummary(
      String ownerId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('bookings')
          .where('ownerId', isEqualTo: ownerId)
          .where('status',
          isEqualTo: BookingStatus.confirmed.name)
          .get();

      final bookings = snapshot.docs
          .map((doc) => BookingModel.fromMap(
          doc.data() as Map<String, dynamic>))
          .toList();

      final double totalEarned = bookings.fold(
          0.0, (sum, b) => sum + b.totalAmount);

      final now = DateTime.now();
      final double thisMonthEarned = bookings
          .where((b) =>
      b.bookingDate.month == now.month &&
          b.bookingDate.year == now.year)
          .fold(0.0, (sum, b) => sum + b.totalAmount);

      final Map<String, double> monthlyData = {};
      for (int i = 5; i >= 0; i--) {
        final month =
        DateTime(now.year, now.month - i, 1);
        final key =
            '${_monthName(month.month)} ${month.year}';
        monthlyData[key] = 0.0;
      }

      for (final booking in bookings) {
        final key =
            '${_monthName(booking.bookingDate.month)} ${booking.bookingDate.year}';
        if (monthlyData.containsKey(key)) {
          monthlyData[key] =
              monthlyData[key]! + booking.totalAmount;
        }
      }

      return {
        'totalEarned': totalEarned,
        'thisMonthEarned': thisMonthEarned,
        'totalBookings': bookings.length,
        'monthlyData': monthlyData,
      };
    } catch (e) {
      debugPrint('❌ getEarningsSummary error: $e');
      return {
        'totalEarned': 0.0,
        'thisMonthEarned': 0.0,
        'totalBookings': 0,
        'monthlyData': <String, double>{},
      };
    }
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}