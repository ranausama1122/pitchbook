import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review_model.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─────────────────────────────────────────
  // ADD A REVIEW
  // Also updates the ground's average rating
  // ─────────────────────────────────────────
  Future<bool> addReview(ReviewModel review) async {
    try {
      // Step 1: Check if user already reviewed this ground
      final existing = await _firestore
          .collection('reviews')
          .where('groundId', isEqualTo: review.groundId)
          .where('userId', isEqualTo: review.userId)
          .get();

      if (existing.docs.isNotEmpty) {
        return false; // User already reviewed — prevent duplicates
      }

      // Step 2: Save the review document
      final DocumentReference docRef =
      _firestore.collection('reviews').doc();

      final ReviewModel reviewWithId = ReviewModel(
        id: docRef.id,
        groundId: review.groundId,
        userId: review.userId,
        userName: review.userName,
        rating: review.rating,
        comment: review.comment,
        createdAt: DateTime.now(),
      );

      await docRef.set(reviewWithId.toMap());

      // Step 3: Update the ground's average rating using a transaction
      // A transaction makes sure no other write interferes while we calculate
      await _firestore.runTransaction((transaction) async {
        final groundRef = _firestore
            .collection('grounds')
            .doc(review.groundId);

        final groundSnap = await transaction.get(groundRef);
        if (!groundSnap.exists) return;

        final data = groundSnap.data() as Map<String, dynamic>;
        final currentRating =
        (data['rating'] ?? 0.0).toDouble();
        final currentTotal =
        (data['totalReviews'] ?? 0) as int;

        // Calculate new average rating
        final newTotal = currentTotal + 1;
        final newRating =
            ((currentRating * currentTotal) + review.rating) /
                newTotal;

        transaction.update(groundRef, {
          'rating': double.parse(newRating.toStringAsFixed(1)),
          'totalReviews': newTotal,
        });
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  // ─────────────────────────────────────────
  // GET ALL REVIEWS FOR A GROUND
  // ─────────────────────────────────────────
  Future<List<ReviewModel>> getGroundReviews(
      String groundId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('reviews')
          .where('groundId', isEqualTo: groundId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ReviewModel.fromMap(
          doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // ─────────────────────────────────────────
  // CHECK IF USER ALREADY REVIEWED THIS GROUND
  // ─────────────────────────────────────────
  Future<bool> hasUserReviewed({
    required String groundId,
    required String userId,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('groundId', isEqualTo: groundId)
          .where('userId', isEqualTo: userId)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // ─────────────────────────────────────────
  // OWNER REPLIES TO A REVIEW
  // ─────────────────────────────────────────
  Future<bool> addOwnerReply({
    required String reviewId,
    required String reply,
  }) async {
    try {
      await _firestore
          .collection('reviews')
          .doc(reviewId)
          .update({'ownerReply': reply});
      return true;
    } catch (e) {
      return false;
    }
  }
}