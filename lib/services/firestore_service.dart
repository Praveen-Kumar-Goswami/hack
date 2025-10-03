import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/driver_model.dart';
import '../models/trip_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Driver operations
  Future<void> createDriver(Driver driver) async {
    try {
      await _firestore
          .collection('drivers')
          .doc(driver.uid)
          .set(driver.toMap());
    } catch (e) {
      throw Exception('Failed to create driver: ${e.toString()}');
    }
  }

  Future<Driver?> getDriver(String uid) async {
    try {
      final doc = await _firestore
          .collection('drivers')
          .doc(uid)
          .get();
      
      if (doc.exists) {
        return Driver.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get driver: ${e.toString()}');
    }
  }

  Future<void> updateDriver(Driver driver) async {
    try {
      final updatedDriver = driver.copyWith(updatedAt: DateTime.now());
      await _firestore
          .collection('drivers')
          .doc(driver.uid)
          .update(updatedDriver.toMap());
    } catch (e) {
      throw Exception('Failed to update driver: ${e.toString()}');
    }
  }

  Future<void> updateDriverStatus(
    String driverId, {
    bool? isOnDuty,
    DateTime? dutyStartTime,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (isOnDuty != null) {
        updateData['isOnDuty'] = isOnDuty;
      }
      if (dutyStartTime != null) {
        updateData['dutyStartTime'] = dutyStartTime.toIso8601String();
      }
      if (latitude != null) {
        updateData['latitude'] = latitude;
      }
      if (longitude != null) {
        updateData['longitude'] = longitude;
      }

      await _firestore
          .collection('drivers')
          .doc(driverId)
          .update(updateData);
    } catch (e) {
      throw Exception('Failed to update driver status: ${e.toString()}');
    }
  }

  Future<void> updateDriverLocation(String driverId, double latitude, double longitude) async {
    try {
      await _firestore
          .collection('drivers')
          .doc(driverId)
          .update({
        'latitude': latitude,
        'longitude': longitude,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update driver location: ${e.toString()}');
    }
  }

  Future<List<Driver>> getOnDutyDrivers() async {
    try {
      final querySnapshot = await _firestore
          .collection('drivers')
          .where('isOnDuty', isEqualTo: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Driver.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get on-duty drivers: ${e.toString()}');
    }
  }

  // Trip operations
  Future<void> createTrip(Trip trip) async {
    try {
      await _firestore
          .collection('trips')
          .doc(trip.id)
          .set(trip.toMap());
    } catch (e) {
      throw Exception('Failed to create trip: ${e.toString()}');
    }
  }

  Future<Trip?> getTrip(String tripId) async {
    try {
      final doc = await _firestore
          .collection('trips')
          .doc(tripId)
          .get();
      
      if (doc.exists) {
        return Trip.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get trip: ${e.toString()}');
    }
  }

  Future<void> updateTripStatus(
    String tripId, 
    TripStatus status, {
    DateTime? startTime,
    DateTime? endTime,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'status': status.toString().split('.').last,
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (startTime != null) {
        updateData['startTime'] = startTime.toIso8601String();
      }
      if (endTime != null) {
        updateData['endTime'] = endTime.toIso8601String();
      }

      await _firestore
          .collection('trips')
          .doc(tripId)
          .update(updateData);
    } catch (e) {
      throw Exception('Failed to update trip status: ${e.toString()}');
    }
  }

  Future<void> completeTrip(
    String tripId, 
    DateTime endTime, {
    double? distance,
    String? notes,
  }) async {
    try {
      final trip = await getTrip(tripId);
      if (trip == null) throw Exception('Trip not found');

      double? duration;
      if (trip.startTime != null) {
        duration = endTime.difference(trip.startTime!).inMinutes.toDouble();
      }

      await _firestore
          .collection('trips')
          .doc(tripId)
          .update({
        'status': TripStatus.completed.toString().split('.').last,
        'endTime': endTime.toIso8601String(),
        'distance': distance,
        'duration': duration,
        'notes': notes,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to complete trip: ${e.toString()}');
    }
  }

  Future<List<Trip>> getTripsByDriver(String driverId) async {
    try {
      final querySnapshot = await _firestore
          .collection('trips')
          .where('driverId', isEqualTo: driverId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Trip.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get trips by driver: ${e.toString()}');
    }
  }

  Future<List<Trip>> getTripsByDriverAndDateRange(
    String driverId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('trips')
          .where('driverId', isEqualTo: driverId)
          .where('createdAt', isGreaterThanOrEqualTo: startDate)
          .where('createdAt', isLessThan: endDate)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Trip.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get trips by date range: ${e.toString()}');
    }
  }

  Future<List<Trip>> getActiveTripsForDriver(String driverId) async {
    try {
      final querySnapshot = await _firestore
          .collection('trips')
          .where('driverId', isEqualTo: driverId)
          .where('status', whereIn: [
            TripStatus.assigned.toString().split('.').last,
            TripStatus.accepted.toString().split('.').last,
            TripStatus.started.toString().split('.').last,
          ])
          .get();

      return querySnapshot.docs
          .map((doc) => Trip.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get active trips: ${e.toString()}');
    }
  }

  // Emergency operations
  Future<void> createEmergencyAlert({
    required String driverId,
    required String type,
    required String message,
    double? latitude,
    double? longitude,
  }) async {
    try {
      await _firestore
          .collection('emergency_alerts')
          .add({
        'driverId': driverId,
        'type': type,
        'message': message,
        'latitude': latitude,
        'longitude': longitude,
        'status': 'active',
        'createdAt': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to create emergency alert: ${e.toString()}');
    }
  }

  // Rating operations
  Future<void> updateDriverRating(String driverId, double rating) async {
    try {
      final driver = await getDriver(driverId);
      if (driver == null) throw Exception('Driver not found');

      // Calculate new average rating
      final newRating = (driver.rating + rating) / 2;

      await _firestore
          .collection('drivers')
          .doc(driverId)
          .update({
        'rating': newRating,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update driver rating: ${e.toString()}');
    }
  }
}

