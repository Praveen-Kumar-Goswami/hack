import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationProvider with ChangeNotifier {
  Position? _currentPosition;
  bool _isLocationEnabled = false;
  bool _isLoading = false;
  String? _errorMessage;
  Stream<Position>? _positionStream;

  Position? get currentPosition => _currentPosition;
  bool get isLocationEnabled => _isLocationEnabled;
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

  Future<bool> checkLocationPermission() async {
    try {
      final permission = await Permission.location.status;
      return permission == PermissionStatus.granted;
    } catch (e) {
      _setError('Failed to check location permission: ${e.toString()}');
      return false;
    }
  }

  Future<bool> requestLocationPermission() async {
    try {
      _setLoading(true);
      _setError(null);

      final permission = await Permission.location.request();
      final isGranted = permission == PermissionStatus.granted;
      
      if (isGranted) {
        _isLocationEnabled = true;
      } else {
        _setError('Location permission is required for this app to function properly.');
      }
      
      notifyListeners();
      return isGranted;
    } catch (e) {
      _setError('Failed to request location permission: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      _setError('Failed to check location service: ${e.toString()}');
      return false;
    }
  }

  Future<void> getCurrentLocation() async {
    try {
      _setLoading(true);
      _setError(null);

      // Check if location service is enabled
      final serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setError('Location services are disabled. Please enable location services.');
        return;
      }

      // Check permission
      final hasPermission = await checkLocationPermission();
      if (!hasPermission) {
        final granted = await requestLocationPermission();
        if (!granted) return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      _currentPosition = position;
      _isLocationEnabled = true;
      notifyListeners();
    } catch (e) {
      _setError('Failed to get current location: ${e.toString()}');
      _isLocationEnabled = false;
    } finally {
      _setLoading(false);
    }
  }

  void startLocationStream() {
    try {
      _positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10, // Update every 10 meters
        ),
      );

      _positionStream!.listen(
        (Position position) {
          _currentPosition = position;
          _isLocationEnabled = true;
          notifyListeners();
        },
        onError: (error) {
          _setError('Location stream error: ${error.toString()}');
          _isLocationEnabled = false;
        },
      );
    } catch (e) {
      _setError('Failed to start location stream: ${e.toString()}');
    }
  }

  void stopLocationStream() {
    _positionStream = null;
    notifyListeners();
  }

  Future<double> calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) async {
    try {
      return Geolocator.distanceBetween(
        startLatitude,
        startLongitude,
        endLatitude,
        endLongitude,
      );
    } catch (e) {
      _setError('Failed to calculate distance: ${e.toString()}');
      return 0.0;
    }
  }

  void clearError() {
    _setError(null);
  }
}

