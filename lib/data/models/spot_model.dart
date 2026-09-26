import 'package:cloud_firestore/cloud_firestore.dart';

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
    final data = doc.data() as Map<String, dynamic>;
    return SpotModel(
      id:        doc.id,
      userId:    data['userId']   as String,
      nickname:  data['nickname'] as String,
      latitude:  (data['latitude']  as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      imageUrl:  data['imageUrl']  as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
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

  SpotModel copyWith({String? imageUrl}) {
    return SpotModel(
      id: id, userId: userId, nickname: nickname,
      latitude: latitude, longitude: longitude,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt, expiresAt: expiresAt, city: city,
    );
  }

  @override
  String toString() => 'SpotModel(id: $id, nickname: $nickname)';
}
