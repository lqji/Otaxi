import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../services/google_maps_service.dart';

const String _mapStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [ { "color": "#f5f5f5" } ]
  },
  {
    "elementType": "labels.icon",
    "stylers": [ { "visibility": "off" } ]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [ { "color": "#616161" } ]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [ { "color": "#f5f5f5" } ]
  },
  {
    "featureType": "administrative.land_parcel",
    "elementType": "labels.text.fill",
    "stylers": [ { "color": "#bdbdbd" } ]
  },
  {
    "featureType": "poi",
    "elementType": "geometry",
    "stylers": [ { "color": "#eeeeee" } ]
  },
  {
    "featureType": "poi",
    "elementType": "labels.text.fill",
    "stylers": [ { "color": "#757575" } ]
  },
  {
    "featureType": "road",
    "elementType": "geometry",
    "stylers": [ { "color": "#ffffff" } ]
  },
  {
    "featureType": "road.arterial",
    "elementType": "labels.text.fill",
    "stylers": [ { "color": "#757575" } ]
  },
  {
    "featureType": "road.highway",
    "elementType": "geometry",
    "stylers": [ { "color": "#dadada" } ]
  },
  {
    "featureType": "road.highway",
    "elementType": "labels.text.fill",
    "stylers": [ { "color": "#616161" } ]
  },
  {
    "featureType": "road.local",
    "elementType": "labels.text.fill",
    "stylers": [ { "color": "#9e9e9e" } ]
  },
  {
    "featureType": "transit.line",
    "elementType": "geometry",
    "stylers": [ { "color": "#e5e5e5" } ]
  },
  {
    "featureType": "transit.station",
    "elementType": "geometry",
    "stylers": [ { "color": "#eeeeee" } ]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [ { "color": "#c9c9c9" } ]
  },
  {
    "featureType": "water",
    "elementType": "labels.text.fill",
    "stylers": [ { "color": "#9e9e9e" } ]
  }
]
''';

class LocationPickerScreen extends StatefulWidget {
  final String title;
  const LocationPickerScreen({super.key, this.title = 'Select Location'});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  LatLng _mapCenter = const LatLng(23.5880, 58.3829); // Default: Muscat
  
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _predictions = [];
  bool _isSearching = false;
  String _currentAddress = 'Move map to select location';
  bool _isMapIdle = true;
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.isNotEmpty) {
        setState(() => _isSearching = true);
        final results = await GoogleMapsService.autocompletePlaces(query);
        setState(() {
          _predictions = results;
          _isSearching = false;
        });
      } else {
        setState(() => _predictions = []);
      }
    });
  }

  Future<void> _selectPlace(String placeId, String description) async {
    FocusScope.of(context).unfocus(); // hide keyboard
    setState(() {
      _predictions = [];
      _searchController.text = description;
      _currentAddress = description;
      _isSearching = true;
    });

    final latLng = await GoogleMapsService.getPlaceDetails(placeId);
    if (latLng != null) {
      final GoogleMapController mapController = await _controller.future;
      mapController.animateCamera(CameraUpdate.newLatLngZoom(latLng, 16.0));
      _mapCenter = latLng;
    }
    setState(() => _isSearching = false);
  }

  Future<void> _reverseGeocodeCurrentCenter() async {
    setState(() {
      _currentAddress = 'Loading address...';
      _isMapIdle = true;
    });
    final address = await GoogleMapsService.reverseGeocode(_mapCenter.latitude, _mapCenter.longitude);
    if (address != null && mounted) {
      setState(() {
        _currentAddress = address;
        _searchController.text = address;
      });
    } else {
      setState(() {
        _currentAddress = 'Unknown Location';
      });
    }
  }

  void _confirmLocation() {
    // Return the selected address string back to the previous screen
    context.pop(_currentAddress);
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(widget.title),
        previousPageTitle: 'Back',
      ),
      child: SafeArea(
        child: Stack(
          children: [
            // Background Map
            GoogleMap(
              mapType: MapType.normal,
              initialCameraPosition: CameraPosition(
                target: _mapCenter,
                zoom: 14.0,
              ),
              onMapCreated: (GoogleMapController controller) {
                controller.setMapStyle(_mapStyle);
                _controller.complete(controller);
                _reverseGeocodeCurrentCenter(); // Get initial address
              },
              onCameraMoveStarted: () {
                setState(() => _isMapIdle = false);
              },
              onCameraMove: (CameraPosition position) {
                _mapCenter = position.target;
              },
              onCameraIdle: _reverseGeocodeCurrentCenter,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              compassEnabled: false,
            ),
            
            // Fixed Center Pin
            Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40.0), // Adjust for pin tip
                child: Icon(
                  CupertinoIcons.location_solid, 
                  color: _isMapIdle ? CupertinoColors.systemRed : CupertinoColors.systemRed.withOpacity(0.5), 
                  size: 50
                ),
              ),
            ),

            // Top Search Bar & Autocomplete Overlay
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemBackground.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: CupertinoColors.systemGrey.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: CupertinoSearchTextField(
                      controller: _searchController,
                      placeholder: 'Search for a location',
                      padding: const EdgeInsets.all(12),
                      onChanged: _onSearchChanged,
                      onSubmitted: _onSearchChanged,
                    ),
                  ),
                  if (_isSearching && _predictions.isEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemBackground.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const CupertinoActivityIndicator(),
                    ),
                  if (_predictions.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      constraints: const BoxConstraints(maxHeight: 250),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemBackground.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: CupertinoColors.systemGrey.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _predictions.length,
                        separatorBuilder: (c, i) => Container(height: 1, color: CupertinoColors.systemGrey5),
                        itemBuilder: (context, index) {
                          final pred = _predictions[index];
                          return CupertinoButton(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            alignment: Alignment.centerLeft,
                            onPressed: () => _selectPlace(pred['place_id'], pred['description']),
                            child: Text(
                              pred['description'],
                              style: const TextStyle(color: CupertinoColors.black, fontSize: 14),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),

            // Bottom Confirm Button
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: Container(
                decoration: BoxDecoration(
                  color: CupertinoColors.systemBackground.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: CupertinoColors.systemGrey.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(CupertinoIcons.placemark, color: CupertinoColors.systemGrey),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _currentAddress,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoButton.filled(
                        onPressed: _isMapIdle ? _confirmLocation : null,
                        child: const Text('Confirm Location'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
