import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import '../../services/supabase_service.dart';
import '../../core/error_handler.dart';
import '../../core/ui_utils.dart';

const String _mapStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [
      { "color": "#f5f5f5" }
    ]
  },
  {
    "elementType": "labels.icon",
    "stylers": [
      { "visibility": "off" }
    ]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [
      { "color": "#616161" }
    ]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [
      { "color": "#f5f5f5" }
    ]
  },
  {
    "featureType": "administrative.land_parcel",
    "elementType": "labels.text.fill",
    "stylers": [
      { "color": "#bdbdbd" }
    ]
  },
  {
    "featureType": "poi",
    "elementType": "geometry",
    "stylers": [
      { "color": "#eeeeee" }
    ]
  },
  {
    "featureType": "poi",
    "elementType": "labels.text.fill",
    "stylers": [
      { "color": "#757575" }
    ]
  },
  {
    "featureType": "road",
    "elementType": "geometry",
    "stylers": [
      { "color": "#ffffff" }
    ]
  },
  {
    "featureType": "road.arterial",
    "elementType": "labels.text.fill",
    "stylers": [
      { "color": "#757575" }
    ]
  },
  {
    "featureType": "road.highway",
    "elementType": "geometry",
    "stylers": [
      { "color": "#dadada" }
    ]
  },
  {
    "featureType": "road.highway",
    "elementType": "labels.text.fill",
    "stylers": [
      { "color": "#616161" }
    ]
  },
  {
    "featureType": "road.local",
    "elementType": "labels.text.fill",
    "stylers": [
      { "color": "#9e9e9e" }
    ]
  },
  {
    "featureType": "transit.line",
    "elementType": "geometry",
    "stylers": [
      { "color": "#e5e5e5" }
    ]
  },
  {
    "featureType": "transit.station",
    "elementType": "geometry",
    "stylers": [
      { "color": "#eeeeee" }
    ]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [
      { "color": "#c9c9c9" }
    ]
  },
  {
    "featureType": "water",
    "elementType": "labels.text.fill",
    "stylers": [
      { "color": "#9e9e9e" }
    ]
  }
]
''';

class LocationSetupScreen extends StatefulWidget {
  final Map<String, dynamic> businessData;
  const LocationSetupScreen({super.key, required this.businessData});

  @override
  State<LocationSetupScreen> createState() => _LocationSetupScreenState();
}

class _LocationSetupScreenState extends State<LocationSetupScreen> {
  LatLng? _currentLocation;
  bool _isLoading = false;
  bool _manualMode = false;
  String _statusMessage = 'We need your default pickup location.';
  
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  LatLng _mapCenter = const LatLng(24.7136, 46.6753); // Riyadh

  Future<void> _fetchLocation() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Triangulating GPS...';
    });
    
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('Location services are disabled.');

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions denied.');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions permanently denied.');
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      final LatLng gpsLatLng = LatLng(position.latitude, position.longitude);

      setState(() {
        _currentLocation = gpsLatLng;
        _mapCenter = gpsLatLng;
        _statusMessage = 'GPS Location found!';
        _isLoading = false;
      });

      if (_manualMode) {
        final GoogleMapController mapController = await _controller.future;
        mapController.animateCamera(CameraUpdate.newLatLngZoom(gpsLatLng, 15.0));
      }
    } catch (e) {
      if (mounted) {
        final friendlyMsg = ErrorHandler.mapException(e);
        UIUtils.showCupertinoErrorDialog(context, 'Location Error', friendlyMsg);
      }
      setState(() {
        _statusMessage = 'GPS Failed. Please select manually.';
        _isLoading = false;
        _manualMode = true;
      });
    }
  }

  Future<void> _saveAndFinish() async {
    final locationToSave = _currentLocation ?? _mapCenter;
    
    setState(() => _isLoading = true);

    try {
      await SupabaseService.saveBusinessProfile(
        name: widget.businessData['name'],
        phone: widget.businessData['phone'],
        type: widget.businessData['type'],
        lat: locationToSave.latitude,
        lng: locationToSave.longitude,
        address: 'Default HQ / Store',
      );
      
      if (mounted) {
        context.go('/onboarding/pending');
      }
    } catch (e) {
      if (mounted) {
        final friendlyMsg = ErrorHandler.mapException(e);
        UIUtils.showCupertinoErrorDialog(context, 'Save Failed', friendlyMsg);
      }
      setState(() {
        _statusMessage = 'Failed to save to cloud.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Set Location'),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: CupertinoColors.systemGrey),
              ),
            ),
            
            if (_currentLocation == null && !_manualMode && !_isLoading) ...[
              const SizedBox(height: 32),
              CupertinoButton.filled(
                onPressed: _fetchLocation,
                child: const Text('Allow GPS Access'),
              ),
              const SizedBox(height: 16),
              CupertinoButton(
                onPressed: () => setState(() => _manualMode = true),
                child: const Text('Pick on Map Manually', style: TextStyle(color: CupertinoColors.systemBlue)),
              ),
            ],

            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(48.0),
                child: CupertinoActivityIndicator(radius: 20),
              ),

            if ((_currentLocation != null || _manualMode) && !_isLoading)
              Expanded(
                child: Stack(
                  children: [
                    GoogleMap(
                      mapType: MapType.normal,
                      initialCameraPosition: CameraPosition(
                        target: _mapCenter,
                        zoom: 15.0,
                      ),
                      onMapCreated: (GoogleMapController controller) {
                        controller.setMapStyle(_mapStyle);
                        _controller.complete(controller);
                      },
                      onCameraMove: (CameraPosition position) {
                        if (_manualMode) {
                          _mapCenter = position.target;
                        }
                      },
                      markers: _currentLocation != null && !_manualMode
                          ? {
                              Marker(
                                markerId: const MarkerId('current_location'),
                                position: _currentLocation!,
                                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                              )
                            }
                          : {},
                      myLocationEnabled: false,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      compassEnabled: false,
                    ),
                    
                    if (_manualMode)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 40.0),
                          child: Icon(CupertinoIcons.location_solid, color: CupertinoColors.systemRed, size: 50),
                        ),
                      ),
                      
                    Positioned(
                      bottom: 30,
                      left: 20,
                      right: 20,
                      child: CupertinoButton.filled(
                        onPressed: _saveAndFinish,
                        child: Text(_manualMode ? 'Confirm Map Pin' : 'Confirm GPS HQ'),
                      ),
                    )
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
