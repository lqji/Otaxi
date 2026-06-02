import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:signature/signature.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import '../../providers/delivery_provider.dart';

class ProofOfDeliveryScreen extends StatefulWidget {
  final String taskId;
  const ProofOfDeliveryScreen({super.key, required this.taskId});

  @override
  State<ProofOfDeliveryScreen> createState() => _ProofOfDeliveryScreenState();
}

class _ProofOfDeliveryScreenState extends State<ProofOfDeliveryScreen> {
  File? _imageFile;
  bool _isUploading = false;
  String _scannedBarcode = '';
  
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: CupertinoColors.black,
    exportBackgroundColor: CupertinoColors.white,
  );

  Future<void> _captureImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
    
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  Future<void> _scanBarcode() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;

    final inputImage = InputImage.fromFilePath(pickedFile.path);
    final barcodeScanner = BarcodeScanner();
    
    try {
      final barcodes = await barcodeScanner.processImage(inputImage);
      if (barcodes.isNotEmpty) {
        setState(() {
          _scannedBarcode = barcodes.first.displayValue ?? 'Unknown Barcode';
        });
      } else {
        setState(() {
          _scannedBarcode = 'No Barcode Found';
        });
      }
    } catch (e) {
      print('Barcode error: $e');
    } finally {
      barcodeScanner.close();
    }
  }

  Future<void> _submit() async {
    if (_imageFile == null || _signatureController.isEmpty) {
      showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('Missing Proof'),
          content: const Text('Both a photo and a signature are required to complete delivery.'),
          actions: [CupertinoDialogAction(child: const Text('OK'), onPressed: () => Navigator.pop(ctx))],
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    // Simulate saving signature and photo to Supabase Storage
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      await context.read<DeliveryProvider>().completeDelivery(widget.taskId, 'https://mock-url.com/pod.jpg');
      context.go('/driver/dashboard');
    }
  }

  @override
  void dispose() {
    _signatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Proof of Delivery'),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text('BARCODE SCAN (OPTIONAL)', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
            ),
            Container(
              decoration: BoxDecoration(color: CupertinoColors.white, borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(CupertinoIcons.barcode, size: 40, color: CupertinoColors.systemBlue),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      _scannedBarcode.isEmpty ? 'Tap to scan barcode' : _scannedBarcode,
                      style: TextStyle(color: _scannedBarcode.isEmpty ? CupertinoColors.systemGrey : CupertinoColors.black, fontSize: 16),
                    ),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: _scanBarcode,
                    child: const Text('Scan'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text('DELIVERY PHOTO (REQUIRED)', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
            ),
            Container(
              height: 200,
              decoration: BoxDecoration(color: CupertinoColors.white, borderRadius: BorderRadius.circular(16)),
              child: _imageFile != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(_imageFile!, fit: BoxFit.cover),
                    )
                  : CupertinoButton(
                      onPressed: _captureImage,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(CupertinoIcons.camera_fill, size: 64, color: CupertinoColors.systemGrey3),
                          SizedBox(height: 16),
                          Text('Take Photo of Package', style: TextStyle(color: CupertinoColors.systemGrey)),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: 24),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text('CUSTOMER SIGNATURE (REQUIRED)', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: CupertinoColors.systemGrey5),
                ),
                child: Signature(
                  controller: _signatureController,
                  height: 200,
                  backgroundColor: CupertinoColors.white,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: CupertinoButton(
                padding: const EdgeInsets.symmetric(vertical: 8),
                onPressed: () => _signatureController.clear(),
                child: const Text('Clear Signature', style: TextStyle(color: CupertinoColors.destructiveRed, fontSize: 14)),
              ),
            ),

            const SizedBox(height: 24),
            if (_isUploading)
              const Center(child: CupertinoActivityIndicator())
            else
              CupertinoButton.filled(
                onPressed: _submit,
                child: const Text('Complete Delivery'),
              ),
          ],
        ),
      ),
    );
  }
}
