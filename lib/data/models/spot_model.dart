import 'package:cloud_firestore/cloud_firestore.dart';

/// Standard lifespan for all Spider-Man beacons and scoops: exactly 3 hours
const Duration kDefaultSpotLifetime = Duration(hours: 3);

class SpotModel {
  final String id;
  final String userId;
  final String nickname;
  final double latitude;
  final double longitude;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String city;

  const SpotModel({
    required this.id,
    required this.userId,
    required this.nickname,
    required this.latitude,
    required this.longitude,
    this.imageUrl,
    required this.createdAt,
    required this.expiresAt,
    required this.city,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  bool get isOwn => false; // set dynamically via userId comparison

  factory SpotModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final now = DateTime.now();
    return SpotModel(
      id:        doc.id,
      userId:    data['userId']   as String? ?? '',
      nickname:  data['nickname'] as String? ?? 'Peter Parker (Earth-616)',
      latitude:  (data['latitude']  as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      imageUrl:  data['imageUrl']  as String?,
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : now,
      expiresAt: data['expiresAt'] is Timestamp
          ? (data['expiresAt'] as Timestamp).toDate()
          : now.add(kDefaultSpotLifetime),
      city:      data['city'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId':    userId,
      'nickname':  nickname,
      'latitude':  latitude,
      'longitude': longitude,
      'imageUrl':  imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiresAt': Timestamp.fromDate(expiresAt),
      'city':      city,
    };
  }

  SpotModel copyWith({
    String? id,
    String? userId,
    String? nickname,
    double? latitude,
    double? longitude,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? expiresAt,
    String? city,
  }) {
    return SpotModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nickname: nickname ?? this.nickname,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      city: city ?? this.city,
    );
  }

  @override
  String toString() => 'SpotModel(id: $id, nickname: $nickname)';
}
