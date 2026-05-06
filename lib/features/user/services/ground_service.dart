import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/ground_model.dart';

class GroundService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─────────────────────────────────────────
  // GET ALL ACTIVE GROUNDS
  // FIX: Removed orderBy — causes index error without setup
  // Sort locally after fetching
  // ─────────────────────────────────────────
  Future<List<GroundModel>> getAllGrounds() async {
    try {
      debugPrint('🔍 Fetching all active grounds...');

      final QuerySnapshot snapshot = await _firestore
          .collection('grounds')
          .where('isActive', isEqualTo: true)
          .get();

      final grounds = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        // FIX: Always inject doc.id if 'id' field is missing
        if (!data.containsKey('id') ||
            (data['id'] as String).isEmpty) {
          data['id'] = doc.id;
        }
        return GroundModel.fromMap(data);
      }).toList();

      // Sort locally by newest first
      grounds.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      debugPrint('✅ Found ${grounds.length} active grounds');
      return grounds;

    } catch (e) {
      debugPrint('❌ getAllGrounds error: $e');
      return [];
    }
  }

  // ─────────────────────────────────────────
  // GET SINGLE GROUND BY ID
  // ─────────────────────────────────────────
  Future<GroundModel?> getGroundById(String groundId) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection('grounds')
          .doc(groundId)
          .get();

      if (!doc.exists) return null;

      final data = doc.data() as Map<String, dynamic>;
      if (!data.containsKey('id') ||
          (data['id'] as String).isEmpty) {
        data['id'] = doc.id;
      }
      return GroundModel.fromMap(data);
    } catch (e) {
      debugPrint('❌ getGroundById error: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────
  // SEARCH GROUNDS
  // ─────────────────────────────────────────
  Future<List<GroundModel>> searchGrounds(String query) async {
    try {
      final allGrounds = await getAllGrounds();
      final lowerQuery = query.toLowerCase();
      return allGrounds.where((ground) {
        return ground.name.toLowerCase().contains(lowerQuery) ||
            ground.area.toLowerCase().contains(lowerQuery) ||
            ground.city.toLowerCase().contains(lowerQuery);
      }).toList();
    } catch (e) {
      debugPrint('❌ searchGrounds error: $e');
      return [];
    }
  }

  // ─────────────────────────────────────────
  // GET BOOKED SLOTS FOR A DATE
  // FIX: Removed whereIn — use single where and filter locally
  // ─────────────────────────────────────────
  Future<List<String>> getBookedSlots({
    required String groundId,
    required DateTime date,
  }) async {
    try {
      final String dateStr =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

      // FIX: Get all non-cancelled bookings for this ground
      final QuerySnapshot snapshot = await _firestore
          .collection('bookings')
          .where('groundId', isEqualTo: groundId)
          .get();

      final bookedSlots = snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .where((data) {
        // Filter out cancelled bookings locally
        final status = data['status'] as String? ?? '';
        if (status == 'cancelled') return false;

        // Match the date
        try {
          final bookingDate =
          DateTime.parse(data['bookingDate']);
          final bookingDateStr =
              '${bookingDate.year}-${bookingDate.month.toString().padLeft(2, '0')}-${bookingDate.day.toString().padLeft(2, '0')}';
          return bookingDateStr == dateStr;
        } catch (e) {
          return false;
        }
      })
          .map((data) => data['startTime'] as String? ?? '')
          .where((time) => time.isNotEmpty)
          .toList();

      return bookedSlots;
    } catch (e) {
      debugPrint('❌ getBookedSlots error: $e');
      return [];
    }
  }
}