import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/auth_provider.dart';
import '../providers/driver_provider.dart';
import '../providers/location_provider.dart';
import '../models/trip_model.dart';
import '../widgets/trip_request_card.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  LatLng? _currentLocation;
  Trip? _currentTrip;
  bool _isTrackingLocation = false;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  Future<void> _initializeLocation() async {
    final locationProvider = Provider.of<LocationProvider>(context, listen: false);
    await locationProvider.getCurrentLocation();
    
    if (locationProvider.currentPosition != null) {
      setState(() {
        _currentLocation = LatLng(
          locationProvider.currentPosition!.latitude,
          locationProvider.currentPosition!.longitude,
        );
      });
      _updateMapLocation();
    }
  }

  void _updateMapLocation() {
    if (_mapController != null && _currentLocation != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLng(_currentLocation!),
      );
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _updateMapLocation();
  }

  void _addMarker(LatLng position, String title, String snippet) {
    setState(() {
      _markers.add(
        Marker(
          markerId: MarkerId(title),
          position: position,
          infoWindow: InfoWindow(
            title: title,
            snippet: snippet,
          ),
        ),
      );
    });
  }

  void _clearMarkers() {
    setState(() {
      _markers.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Stack(
        children: [
          // Google Map
          _buildGoogleMap(),
          
          // Top controls
          _buildTopControls(),
          
          // Bottom trip info
          _buildBottomTripInfo(),
        ],
      ),
    );
  }

  Widget _buildGoogleMap() {
    return Consumer<LocationProvider>(
      builder: (context, locationProvider, child) {
        if (locationProvider.currentPosition == null) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading location...'),
              ],
            ),
          );
        }

        return GoogleMap(
          onMapCreated: _onMapCreated,
          initialCameraPosition: CameraPosition(
            target: LatLng(
              locationProvider.currentPosition!.latitude,
              locationProvider.currentPosition!.longitude,
            ),
            zoom: 15.0,
          ),
          markers: _markers,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          onTap: (LatLng position) {
            // Handle map tap if needed
          },
        );
      },
    );
  }

  Widget _buildTopControls() {
    return Positioned(
      top: 50,
      left: 20,
      right: 20,
      child: Row(
        children: [
          // Location button
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              onPressed: _updateMapLocation,
              icon: const Icon(Icons.my_location),
              color: const Color(0xFFD32F2F),
            ),
          ),
          const SizedBox(width: 12),
          
          // Status indicator
          Expanded(
            child: Consumer<DriverProvider>(
              builder: (context, driverProvider, child) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: driverProvider.isOnDuty ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        driverProvider.isOnDuty ? 'ON DUTY - Available for trips' : 'OFF DUTY',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomTripInfo() {
    return Consumer<DriverProvider>(
      builder: (context, driverProvider, child) {
        if (driverProvider.currentTrip == null) {
          return _buildNoTripInfo();
        }

        return _buildTripInfo(driverProvider.currentTrip!);
      },
    );
  }

  Widget _buildNoTripInfo() {
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.local_ambulance,
              size: 48,
              color: Color(0xFFD32F2F),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Active Trip',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You will receive notifications when a trip is assigned to you.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Consumer<DriverProvider>(
              builder: (context, driverProvider, child) {
                return ElevatedButton.icon(
                  onPressed: driverProvider.isOnDuty ? null : () {
                    // Handle start duty
                    final authProvider = Provider.of<AuthProvider>(context, listen: false);
                    if (authProvider.driver != null) {
                      driverProvider.toggleDutyStatus(authProvider.driver!.uid);
                    }
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: Text(driverProvider.isOnDuty ? 'On Duty' : 'Start Duty'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD32F2F),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripInfo(Trip trip) {
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: TripRequestCard(
        trip: trip,
        onAccept: () => _acceptTrip(trip.id),
        onStart: () => _startTrip(trip.id),
        onComplete: () => _completeTrip(trip.id),
        onCancel: () => _cancelTrip(trip.id),
      ),
    );
  }

  Future<void> _acceptTrip(String tripId) async {
    final driverProvider = Provider.of<DriverProvider>(context, listen: false);
    await driverProvider.acceptTrip(tripId);
    
    // Add markers for pickup and hospital locations
    if (driverProvider.currentTrip != null) {
      final trip = driverProvider.currentTrip!;
      _addMarker(
        LatLng(trip.pickupLatitude, trip.pickupLongitude),
        'Pickup Location',
        trip.pickupAddress,
      );
      _addMarker(
        LatLng(trip.hospitalLatitude, trip.hospitalLongitude),
        'Hospital',
        trip.hospitalAddress,
      );
    }
  }

  Future<void> _startTrip(String tripId) async {
    final driverProvider = Provider.of<DriverProvider>(context, listen: false);
    await driverProvider.startTrip(tripId);
  }

  Future<void> _completeTrip(String tripId) async {
    final driverProvider = Provider.of<DriverProvider>(context, listen: false);
    await driverProvider.completeTrip(tripId);
    _clearMarkers();
  }

  Future<void> _cancelTrip(String tripId) async {
    final driverProvider = Provider.of<DriverProvider>(context, listen: false);
    await driverProvider.cancelTrip(tripId, 'Driver cancelled');
    _clearMarkers();
  }
}
