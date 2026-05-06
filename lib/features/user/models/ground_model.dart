// This represents one cricket ground in our app.
// Maps to a document in Firestore 'grounds' collection.

class GroundModel {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String city;
  final String area;
  final String address;
  final double pricePerHour;
  final double rating;
  final int totalReviews;
  final String groundType;      // 'Turf', 'Natural Grass', 'Indoor'
  final List<String> facilities; // ['Floodlights', 'Parking', ...]
  final List<String> imageUrls;
  final String openTime;         // '06:00'
  final String closeTime;        // '23:00'
  final bool isActive;
  final DateTime createdAt;

  GroundModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.city,
    required this.area,
    required this.address,
    required this.pricePerHour,
    this.rating = 0.0,
    this.totalReviews = 0,
    required this.groundType,
    required this.facilities,
    required this.imageUrls,
    required this.openTime,
    required this.closeTime,
    this.isActive = true,
    required this.createdAt,
  });

  // Full location string
  String get location => '$area, $city';

  // Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'city': city,
      'area': area,
      'address': address,
      'pricePerHour': pricePerHour,
      'rating': rating,
      'totalReviews': totalReviews,
      'groundType': groundType,
      'facilities': facilities,
      'imageUrls': imageUrls,
      'openTime': openTime,
      'closeTime': closeTime,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Convert Firestore map to GroundModel
  factory GroundModel.fromMap(Map<String, dynamic> map) {
    return GroundModel(
      id: map['id'] ?? '',
      ownerId: map['ownerId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      city: map['city'] ?? '',
      area: map['area'] ?? '',
      address: map['address'] ?? '',
      pricePerHour: (map['pricePerHour'] ?? 0).toDouble(),
      rating: (map['rating'] ?? 0).toDouble(),
      totalReviews: map['totalReviews'] ?? 0,
      groundType: map['groundType'] ?? 'Turf',
      facilities: List<String>.from(map['facilities'] ?? []),
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      openTime: map['openTime'] ?? '06:00',
      closeTime: map['closeTime'] ?? '23:00',
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.parse(
        map['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}