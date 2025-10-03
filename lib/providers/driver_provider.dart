import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/driver_model.dart';
import '../models/trip_model.dart';
import '../services/firestore_service.dart';

class DriverProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  bool _isOnDuty = false;
  DateTime? _dutyStartTime;
  Duration _totalWorkTime = Duration.zero;
  int _todayTripsCount = 0;
  Trip? _currentTrip;
  List<Trip> _tripHistory = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  bool get isOnDuty => _isOnDuty;
  DateTime? get dutyStartTime => _dutyStartTime;
  Duration get totalWorkTime => _totalWorkTime;
  int get todayTripsCount => _todayTripsCount;
  Trip? get currentTrip => _currentTrip;
  List<Trip> get tripHistory => _tripHistory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<void> toggleDutyStatus(String driverId) async {
    try {
      _setLoading(true);
      _setError(null);

      if (_isOnDuty) {
        // Going off duty
        await _endDuty(driverId);
      } else {
        // Going on duty
        await _startDuty(driverId);
      }
    } catch (e) {
      _setError('Failed to toggle duty status: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _startDuty(String driverId) async {
    try {
      final now = DateTime.now();
      _isOnDuty = true;
      _dutyStartTime = now;
      
      // Update driver status in Firestore
      await _firestoreService.updateDriverStatus(
        driverId, 
        isOnDuty: true, 
        dutyStartTime: now,
      );
      
      // Start location tracking
      await _startLocationTracking(driverId);
      
      notifyListeners();
    } catch (e) {
      _isOnDuty = false;
      _dutyStartTime = null;
      _setError('Failed to start duty: ${e.toString()}');
    }
  }

  Future<void> _endDuty(String driverId) async {
    try {
      if (_dutyStartTime != null) {
        final workDuration = DateTime.now().difference(_dutyStartTime!);
        _totalWorkTime += workDuration;
      }
      
      _isOnDuty = false;
      _dutyStartTime = null;
      
      // Update driver status in Firestore
      await _firestoreService.updateDriverStatus(
        driverId, 
        isOnDuty: false, 
        dutyStartTime: null,
      );
      
      // Stop location tracking
      await _stopLocationTracking(driverId);
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to end duty: ${e.toString()}');
    }
  }

  Future<void> _startLocationTracking(String driverId) async {
    // This would be implemented with background location tracking
    // For now, we'll just update the location periodically
    _updateLocation(driverId);
  }

  Future<void> _stopLocationTracking(String driverId) async {
    // Stop background location tracking
  }

  Future<void> _updateLocation(String driverId) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      await _firestoreService.updateDriverLocation(
        driverId,
        position.latitude,
        position.longitude,
      );
    } catch (e) {
      _setError('Failed to update location: ${e.toString()}');
    }
  }

  Future<void> loadTodayTripsCount(String driverId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      
      final trips = await _firestoreService.getTripsByDriverAndDateRange(
        driverId,
        startOfDay,
        endOfDay,
      );
      
      _todayTripsCount = trips.length;
      notifyListeners();
    } catch (e) {
      _setError('Failed to load today\'s trips: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadTripHistory(String driverId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final trips = await _firestoreService.getTripsByDriver(driverId);
      _tripHistory = trips;
      notifyListeners();
    } catch (e) {
      _setError('Failed to load trip history: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> acceptTrip(String tripId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _firestoreService.updateTripStatus(tripId, TripStatus.accepted);
      
      // Load the trip details
      final trip = await _firestoreService.getTrip(tripId);
      if (trip != null) {
        _currentTrip = trip;
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to accept trip: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> startTrip(String tripId) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final startTime = DateTime.now();
      await _firestoreService.updateTripStatus(tripId, TripStatus.started, startTime: startTime);
      
      if (_currentTrip != null) {
        _currentTrip = _currentTrip!.copyWith(
          status: TripStatus.started,
          startTime: startTime,
        );
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to start trip: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> completeTrip(String tripId, {double? distance, String? notes}) async {
    try {
      _setLoading(true);
      _setError(null);
      
      final endTime = DateTime.now();
      await _firestoreService.completeTrip(tripId, endTime, distance: distance, notes: notes);
      
      // Update today's trip count
      _todayTripsCount++;
      
      // Clear current trip
      _currentTrip = null;
      
      // Reload trip history
      if (_isOnDuty) {
        // Get driver ID from current context - this should be passed as parameter
        // For now, we'll reload the history
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to complete trip: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> cancelTrip(String tripId, String reason) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _firestoreService.updateTripStatus(tripId, TripStatus.cancelled);
      
      _currentTrip = null;
      notifyListeners();
    } catch (e) {
      _setError('Failed to cancel trip: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _setError(null);
  }
}

