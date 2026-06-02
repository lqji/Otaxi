import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import '../../services/supabase_service.dart';

class InspectionScreen extends StatefulWidget {
  const InspectionScreen({super.key});

  @override
  State<InspectionScreen> createState() => _InspectionScreenState();
}

class _InspectionScreenState extends State<InspectionScreen> {
  bool _tirePressureOk = true;
  bool _damageReported = false;
  double _fuelLevel = 1.0;
  XFile? _photo;
  bool _isLoading = false;

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final photo = await picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      setState(() => _photo = photo);
    }
  }

  Future<void> _submit() async {
    if (_photo == null) {
      showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('Photo Required'),
          content: const Text('Please take a clear photo of your vehicle before starting your shift.'),
          actions: [CupertinoDialogAction(child: const Text('OK'), onPressed: () => Navigator.pop(ctx))],
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await SupabaseService.saveInspection(
        tirePressureOk: _tirePressureOk,
        fuelLevel: _fuelLevel,
        damageReported: _damageReported,
        photoPath: _photo!.path,
      );
      
      if (mounted) {
        context.go('/driver/dashboard');
      }
    } catch (e) {
      print('Inspection error: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Pre-Trip Inspection'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          children: [
            const Icon(CupertinoIcons.checkmark_shield_fill, size: 80, color: CupertinoColors.systemGreen),
            const SizedBox(height: 16),
            const Text(
              'Safety First',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Complete your daily vehicle inspection before accepting deliveries.',
              textAlign: TextAlign.center,
              style: TextStyle(color: CupertinoColors.systemGrey),
            ),
            const SizedBox(height: 32),

            CupertinoFormSection.insetGrouped(
              header: const Text('VEHICLE STATUS'),
              children: [
                CupertinoListTile(
                  title: const Text('Tire Pressure OK'),
                  trailing: CupertinoSwitch(
                    value: _tirePressureOk,
                    onChanged: (v) => setState(() => _tirePressureOk = v),
                  ),
                ),
                CupertinoListTile(
                  title: const Text('New Damage Reported'),
                  trailing: CupertinoSwitch(
                    value: _damageReported,
                    onChanged: (v) => setState(() => _damageReported = v),
                  ),
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 8),
              child: Text('FUEL LEVEL', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
            ),
            CupertinoFormSection.insetGrouped(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Icon(CupertinoIcons.battery_0, color: CupertinoColors.systemGrey),
                      Expanded(
                        child: CupertinoSlider(
                          value: _fuelLevel,
                          onChanged: (v) => setState(() => _fuelLevel = v),
                        ),
                      ),
                      const Icon(CupertinoIcons.battery_100, color: CupertinoColors.systemGrey),
                    ],
                  ),
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 8),
              child: Text('VEHICLE PHOTO (REQUIRED)', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
            ),
            if (_photo != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(File(_photo!.path), height: 200, fit: BoxFit.cover),
              ),
            const SizedBox(height: 16),
            CupertinoButton(
              color: CupertinoColors.systemGrey6,
              onPressed: _takePhoto,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(CupertinoIcons.camera_fill, color: _photo == null ? CupertinoColors.systemBlue : CupertinoColors.systemGreen),
                  const SizedBox(width: 8),
                  Text(_photo == null ? 'Take Photo' : 'Retake Photo', style: const TextStyle(color: CupertinoColors.black)),
                ],
              ),
            ),

            const SizedBox(height: 32),
            if (_isLoading)
              const CupertinoActivityIndicator()
            else
              CupertinoButton.filled(
                onPressed: _submit,
                child: const Text('Start Shift'),
              ),
          ],
        ),
      ),
    );
  }
}
