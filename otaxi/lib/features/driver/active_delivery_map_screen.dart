import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/delivery_provider.dart';
import '../../models/delivery_task.dart';
import '../../core/design_system.dart';

class ActiveDeliveryMapScreen extends StatefulWidget {
  final String taskId;
  const ActiveDeliveryMapScreen({super.key, required this.taskId});

  @override
  State<ActiveDeliveryMapScreen> createState() => _ActiveDeliveryMapScreenState();
}

class _ActiveDeliveryMapScreenState extends State<ActiveDeliveryMapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  StreamSubscription<Position>? _positionStream;
  LatLng? _currentLocation;
  LatLng _dropOffLocation = const LatLng(24.7136, 46.6753); // Default fallback

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndStartTracking();
  }

  Future<void> _checkPermissionsAndStartTracking() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    
    if (permission == LocationPermission.deniedForever) return;

    final initialPos = await Geolocator.getCurrentPosition();
    setState(() => _currentLocation = LatLng(initialPos.latitude, initialPos.longitude));

    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: _currentLocation!, zoom: 15),
    ));

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 10),
    ).listen((Position position) {
      setState(() => _currentLocation = LatLng(position.latitude, position.longitude));
    });
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  Set<Polyline> _buildPolylines() {
    if (_currentLocation == null) return {};
    return {
      Polyline(
        polylineId: const PolylineId('route'),
        color: AppTheme.primaryAccent,
        width: 5,
        points: [_currentLocation!, _dropOffLocation],
      )
    };
  }

  @override
  Widget build(BuildContext context) {
    final task = context.watch<DeliveryProvider>().allTasks.firstWhere(
      (t) => t.id == widget.taskId,
      orElse: () => DeliveryTask(id: widget.taskId, pickupAddress: 'Unknown', dropoffAddress: 'Unknown', recipientPhone: '', status: DeliveryStatus.assigned),
    );

    // Mock dropoff location since we don't have Geocoding setup yet
    _dropOffLocation = const LatLng(24.7250, 46.6850);

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('Task ${widget.taskId}'),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: const CameraPosition(target: LatLng(24.7136, 46.6753), zoom: 11),
              onMapCreated: (GoogleMapController controller) => _controller.complete(controller),
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              polylines: _buildPolylines(),
              markers: {
                if (_currentLocation != null)
                  Marker(
                    markerId: const MarkerId('driver'),
                    position: _currentLocation!,
                    icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                  ),
                Marker(
                  markerId: const MarkerId('dropoff'),
                  position: _dropOffLocation,
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                ),
              },
            ),
            
            // ETA Overlay (Glassmorphism)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: GlassContainer(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(CupertinoIcons.car_detailed, color: CupertinoColors.white, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ETA: 12 mins', style: AppTheme.headingStyle.copyWith(color: CupertinoColors.white, fontSize: 20)),
                          Text('Destination: ${task.dropoffAddress}', style: AppTheme.bodyStyle.copyWith(color: CupertinoColors.systemGrey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Controls (Glassmorphism)
            Positioned(
              bottom: 32,
              left: 16,
              right: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CupertinoButton(
                        color: CupertinoColors.destructiveRed.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(30),
                        padding: const EdgeInsets.all(16),
                        onPressed: () {
                          // Panic logic
                        },
                        child: const Icon(CupertinoIcons.exclamationmark_triangle_fill, color: CupertinoColors.white),
                      ),
                      CupertinoButton(
                        color: CupertinoColors.systemGreen.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(30),
                        padding: const EdgeInsets.all(16),
                        onPressed: () {
                          // Call logic
                        },
                        child: const Icon(CupertinoIcons.phone_fill, color: CupertinoColors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CupertinoButton(
                    color: AppTheme.primaryAccent,
                    onPressed: () => context.push('/driver/task/${widget.taskId}/pod'),
                    child: Text('Arrived at Drop-off', style: AppTheme.bodyStyle.copyWith(color: CupertinoColors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
