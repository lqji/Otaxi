import 'package:flutter/cupertino.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  State<CustomerDashboardScreen> createState() => _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  final LatLng _driverLocation = const LatLng(24.7136, 46.6753); // Mock driver location
  final LatLng _myLocation = const LatLng(24.7250, 46.6850); // Mock customer location
  
  bool _leaveAtDoor = false;
  final TextEditingController _notesController = TextEditingController();

  void _showTippingDialog() {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Rate & Tip'),
        content: const Column(
          children: [
            SizedBox(height: 16),
            Text('Rate your delivery experience:'),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.star_fill, color: CupertinoColors.systemYellow),
                Icon(CupertinoIcons.star_fill, color: CupertinoColors.systemYellow),
                Icon(CupertinoIcons.star_fill, color: CupertinoColors.systemYellow),
                Icon(CupertinoIcons.star_fill, color: CupertinoColors.systemYellow),
                Icon(CupertinoIcons.star, color: CupertinoColors.systemGrey),
              ],
            ),
            SizedBox(height: 16),
            Text('Add a tip for the driver:'),
          ],
        ),
        actions: [
          CupertinoDialogAction(child: const Text('\$2'), onPressed: () => Navigator.pop(ctx)),
          CupertinoDialogAction(child: const Text('\$5'), onPressed: () => Navigator.pop(ctx)),
          CupertinoDialogAction(child: const Text('\$10'), onPressed: () => Navigator.pop(ctx)),
          CupertinoDialogAction(child: const Text('No Tip', style: TextStyle(color: CupertinoColors.systemGrey)), onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('My Delivery'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Text('Return Issue'),
          onPressed: () {
            showCupertinoDialog(
              context: context,
              builder: (ctx) => CupertinoAlertDialog(
                title: const Text('Self Service Return'),
                content: const Text('This will generate an RMA label and alert dispatch.'),
                actions: [
                  CupertinoDialogAction(child: const Text('Cancel'), onPressed: () => Navigator.pop(ctx)),
                  CupertinoDialogAction(child: const Text('Generate RMA', style: TextStyle(color: CupertinoColors.destructiveRed)), onPressed: () => Navigator.pop(ctx)),
                ],
              ),
            );
          },
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Tracking Map
            Expanded(
              flex: 2,
              child: Stack(
                children: [
                  GoogleMap(
                    mapType: MapType.normal,
                    initialCameraPosition: CameraPosition(target: _driverLocation, zoom: 13.0),
                    markers: {
                      Marker(
                        markerId: const MarkerId('driver'),
                        position: _driverLocation,
                        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                        infoWindow: const InfoWindow(title: 'Driver'),
                      ),
                      Marker(
                        markerId: const MarkerId('me'),
                        position: _myLocation,
                        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                        infoWindow: const InfoWindow(title: 'My Location'),
                      ),
                    },
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: CupertinoColors.white, borderRadius: BorderRadius.circular(16)),
                      child: const Row(
                        children: [
                          Icon(CupertinoIcons.car_detailed, color: CupertinoColors.systemBlue),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Driver is 5 mins away', style: TextStyle(fontWeight: FontWeight.bold)),
                                Text('Toyota Corolla • 1234 ABC', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
            
            // Delivery Customization
            Expanded(
              flex: 1,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  CupertinoFormSection.insetGrouped(
                    header: const Text('DELIVERY OPTIONS'),
                    children: [
                      CupertinoListTile(
                        title: const Text('Leave at Door'),
                        trailing: CupertinoSwitch(
                          value: _leaveAtDoor,
                          onChanged: (v) => setState(() => _leaveAtDoor = v),
                        ),
                      ),
                      CupertinoTextFormFieldRow(
                        controller: _notesController,
                        prefix: const Icon(CupertinoIcons.doc_text, color: CupertinoColors.systemGrey),
                        placeholder: 'Gate code, instructions...',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  CupertinoButton.filled(
                    onPressed: _showTippingDialog,
                    child: const Text('Rate & Tip Driver (Simulate)'),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
