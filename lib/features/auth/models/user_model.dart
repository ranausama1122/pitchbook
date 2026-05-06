// This class represents a user in our app.
// It maps to a Firestore document in the 'users' collection.

class UserModel {
  final String uid;          // Firebase Auth unique ID
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;         // 'player' or 'owner'
  final String? profileImage;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.role,
    this.profileImage,
    required this.createdAt,
  });

  // Full name helper
  String get fullName => '$firstName $lastName';

  // Convert UserModel → Map so we can save to Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'role': role,
      'profileImage': profileImage,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Convert Firestore Map → UserModel
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? 'player',
      profileImage: map['profileImage'],
      createdAt: DateTime.parse(
        map['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  // Create a copy with some fields changed
  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? phone,
    String? profileImage,
  }) {
    return UserModel(
      uid: uid,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email,
      phone: phone ?? this.phone,
      role: role,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt,
    );
  }
}