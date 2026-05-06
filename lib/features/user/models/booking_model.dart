// Represents one booking in the 'bookings' Firestore collection

enum BookingStatus { pending, confirmed, cancelled, completed }

class BookingModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String groundId;
  final String groundName;
  final String groundArea;
  final String ownerId;
  final DateTime bookingDate;
  final String timeSlot;       // '08:00 AM - 10:00 AM'
  final String startTime;      // '08:00'
  final String endTime;        // '10:00'
  final int durationHours;
  final double totalAmount;
  final BookingStatus status;
  final String paymentMethod;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.groundId,
    required this.groundName,
    required this.groundArea,
    required this.ownerId,
    required this.bookingDate,
    required this.timeSlot,
    required this.startTime,
    required this.endTime,
    required this.durationHours,
    required this.totalAmount,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
  });

  // Helper — readable status text
  String get statusText {
    switch (status) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.completed:
        return 'Completed';
    }
  }

  // Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'groundId': groundId,
      'groundName': groundName,
      'groundArea': groundArea,
      'ownerId': ownerId,
      'bookingDate': bookingDate.toIso8601String(),
      'timeSlot': timeSlot,
      'startTime': startTime,
      'endTime': endTime,
      'durationHours': durationHours,
      'totalAmount': totalAmount,
      'status': status.name,
      'paymentMethod': paymentMethod,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Convert Firestore map to BookingModel
  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userPhone: map['userPhone'] ?? '',
      groundId: map['groundId'] ?? '',
      groundName: map['groundName'] ?? '',
      groundArea: map['groundArea'] ?? '',
      ownerId: map['ownerId'] ?? '',
      bookingDate: DateTime.parse(map['bookingDate']),
      timeSlot: map['timeSlot'] ?? '',
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      durationHours: map['durationHours'] ?? 1,
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      status: BookingStatus.values.firstWhere(
            (e) => e.name == map['status'],
        orElse: () => BookingStatus.pending,
      ),
      paymentMethod: map['paymentMethod'] ?? '',
      createdAt: DateTime.parse(
        map['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}