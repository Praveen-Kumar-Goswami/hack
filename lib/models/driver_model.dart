class Driver {
  final String uid;
  final String phoneNumber;
  final String fullName;
  final String email;
  final String hospitalId;
  final String ambulanceNumber;
  final String? aadhaarImageUrl;
  final String? profileImageUrl;
  final bool isOnDuty;
  final DateTime? dutyStartTime;
  final double? latitude;
  final double? longitude;
  final double rating;
  final int totalTrips;
  final DateTime createdAt;
  final DateTime updatedAt;

  Driver({
    required this.uid,
    required this.phoneNumber,
    required this.fullName,
    required this.email,
    required this.hospitalId,
    required this.ambulanceNumber,
    this.aadhaarImageUrl,
    this.profileImageUrl,
    this.isOnDuty = false,
    this.dutyStartTime,
    this.latitude,
    this.longitude,
    this.rating = 0.0,
    this.totalTrips = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'phoneNumber': phoneNumber,
      'fullName': fullName,
      'email': email,
      'hospitalId': hospitalId,
      'ambulanceNumber': ambulanceNumber,
      'aadhaarImageUrl': aadhaarImageUrl,
      'profileImageUrl': profileImageUrl,
      'isOnDuty': isOnDuty,
      'dutyStartTime': dutyStartTime?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'totalTrips': totalTrips,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Driver.fromMap(Map<String, dynamic> map) {
    return Driver(
      uid: map['uid'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      hospitalId: map['hospitalId'] ?? '',
      ambulanceNumber: map['ambulanceNumber'] ?? '',
      aadhaarImageUrl: map['aadhaarImageUrl'],
      profileImageUrl: map['profileImageUrl'],
      isOnDuty: map['isOnDuty'] ?? false,
      dutyStartTime: map['dutyStartTime'] != null 
          ? DateTime.parse(map['dutyStartTime']) 
          : null,
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      rating: map['rating']?.toDouble() ?? 0.0,
      totalTrips: map['totalTrips'] ?? 0,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Driver copyWith({
    String? uid,
    String? phoneNumber,
    String? fullName,
    String? email,
    String? hospitalId,
    String? ambulanceNumber,
    String? aadhaarImageUrl,
    String? profileImageUrl,
    bool? isOnDuty,
    DateTime? dutyStartTime,
    double? latitude,
    double? longitude,
    double? rating,
    int? totalTrips,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Driver(
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      hospitalId: hospitalId ?? this.hospitalId,
      ambulanceNumber: ambulanceNumber ?? this.ambulanceNumber,
      aadhaarImageUrl: aadhaarImageUrl ?? this.aadhaarImageUrl,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      isOnDuty: isOnDuty ?? this.isOnDuty,
      dutyStartTime: dutyStartTime ?? this.dutyStartTime,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? this.rating,
      totalTrips: totalTrips ?? this.totalTrips,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

