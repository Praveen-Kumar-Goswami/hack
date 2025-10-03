class Trip {
  final String id;
  final String driverId;
  final String patientId;
  final String patientName;
  final String patientPhone;
  final String pickupAddress;
  final String hospitalAddress;
  final double pickupLatitude;
  final double pickupLongitude;
  final double hospitalLatitude;
  final double hospitalLongitude;
  final TripStatus status;
  final DateTime? startTime;
  final DateTime? endTime;
  final double? distance;
  final double? duration;
  final String? notes;
  final double? rating;
  final String? review;
  final DateTime createdAt;
  final DateTime updatedAt;

  Trip({
    required this.id,
    required this.driverId,
    required this.patientId,
    required this.patientName,
    required this.patientPhone,
    required this.pickupAddress,
    required this.hospitalAddress,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.hospitalLatitude,
    required this.hospitalLongitude,
    this.status = TripStatus.assigned,
    this.startTime,
    this.endTime,
    this.distance,
    this.duration,
    this.notes,
    this.rating,
    this.review,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'driverId': driverId,
      'patientId': patientId,
      'patientName': patientName,
      'patientPhone': patientPhone,
      'pickupAddress': pickupAddress,
      'hospitalAddress': hospitalAddress,
      'pickupLatitude': pickupLatitude,
      'pickupLongitude': pickupLongitude,
      'hospitalLatitude': hospitalLatitude,
      'hospitalLongitude': hospitalLongitude,
      'status': status.toString().split('.').last,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'distance': distance,
      'duration': duration,
      'notes': notes,
      'rating': rating,
      'review': review,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Trip.fromMap(Map<String, dynamic> map) {
    return Trip(
      id: map['id'] ?? '',
      driverId: map['driverId'] ?? '',
      patientId: map['patientId'] ?? '',
      patientName: map['patientName'] ?? '',
      patientPhone: map['patientPhone'] ?? '',
      pickupAddress: map['pickupAddress'] ?? '',
      hospitalAddress: map['hospitalAddress'] ?? '',
      pickupLatitude: map['pickupLatitude']?.toDouble() ?? 0.0,
      pickupLongitude: map['pickupLongitude']?.toDouble() ?? 0.0,
      hospitalLatitude: map['hospitalLatitude']?.toDouble() ?? 0.0,
      hospitalLongitude: map['hospitalLongitude']?.toDouble() ?? 0.0,
      status: TripStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => TripStatus.assigned,
      ),
      startTime: map['startTime'] != null 
          ? DateTime.parse(map['startTime']) 
          : null,
      endTime: map['endTime'] != null 
          ? DateTime.parse(map['endTime']) 
          : null,
      distance: map['distance']?.toDouble(),
      duration: map['duration']?.toDouble(),
      notes: map['notes'],
      rating: map['rating']?.toDouble(),
      review: map['review'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Trip copyWith({
    String? id,
    String? driverId,
    String? patientId,
    String? patientName,
    String? patientPhone,
    String? pickupAddress,
    String? hospitalAddress,
    double? pickupLatitude,
    double? pickupLongitude,
    double? hospitalLatitude,
    double? hospitalLongitude,
    TripStatus? status,
    DateTime? startTime,
    DateTime? endTime,
    double? distance,
    double? duration,
    String? notes,
    double? rating,
    String? review,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Trip(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      patientPhone: patientPhone ?? this.patientPhone,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      hospitalAddress: hospitalAddress ?? this.hospitalAddress,
      pickupLatitude: pickupLatitude ?? this.pickupLatitude,
      pickupLongitude: pickupLongitude ?? this.pickupLongitude,
      hospitalLatitude: hospitalLatitude ?? this.hospitalLatitude,
      hospitalLongitude: hospitalLongitude ?? this.hospitalLongitude,
      status: status ?? this.status,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      distance: distance ?? this.distance,
      duration: duration ?? this.duration,
      notes: notes ?? this.notes,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum TripStatus {
  assigned,
  accepted,
  started,
  completed,
  cancelled,
}

