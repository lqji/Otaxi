import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import '../../services/supabase_service.dart';
import '../../core/error_handler.dart';
import '../../core/ui_utils.dart';

class DriverSetupScreen extends StatefulWidget {
  const DriverSetupScreen({super.key});

  @override
  State<DriverSetupScreen> createState() => _DriverSetupScreenState();
}

class _DriverSetupScreenState extends State<DriverSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _licenseController = TextEditingController();
  
  String _vehicleType = 'Car';
  bool _isLoading = false;

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    try {
      await SupabaseService.saveDriverProfile(
        name: _nameController.text.trim(),
        phone: '+968${_phoneController.text.trim()}',
        vehicleType: _vehicleType,
        licensePlate: _licenseController.text.trim().toUpperCase(),
      );
      
      if (mounted) {
        context.go('/onboarding/pending');
      }
    } catch (e) {
      if (mounted) {
        final friendlyMsg = ErrorHandler.mapException(e);
        UIUtils.showCupertinoErrorDialog(context, 'Setup Failed', friendlyMsg);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Driver Setup'),
      ),
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            children: [
              const Icon(CupertinoIcons.car_detailed, size: 80, color: CupertinoColors.systemBlue),
              const SizedBox(height: 24),
              const Text(
                'Join the Fleet',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Complete your profile to start receiving deliveries.',
                textAlign: TextAlign.center,
                style: TextStyle(color: CupertinoColors.systemGrey),
              ),
              const SizedBox(height: 32),
              
              CupertinoFormSection.insetGrouped(
                header: const Text('PERSONAL DETAILS'),
                children: [
                  CupertinoTextFormFieldRow(
                    controller: _nameController,
                    prefix: const Icon(CupertinoIcons.person, color: CupertinoColors.systemGrey),
                    placeholder: 'Full Legal Name',
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  CupertinoTextFormFieldRow(
                    controller: _phoneController,
                    prefix: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(CupertinoIcons.phone, color: CupertinoColors.systemGrey),
                        SizedBox(width: 8),
                        Text('+968', style: TextStyle(color: CupertinoColors.systemGrey)),
                      ],
                    ),
                    placeholder: 'Phone Number',
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                ],
              ),
              
              CupertinoFormSection.insetGrouped(
                header: const Text('VEHICLE DETAILS'),
                children: [
                  CupertinoTextFormFieldRow(
                    prefix: const Icon(CupertinoIcons.car, color: CupertinoColors.systemGrey),
                    placeholder: 'Vehicle Type',
                    readOnly: true,
                    initialValue: _vehicleType,
                    onTap: () {
                      _showVehiclePicker(context);
                    },
                  ),
                  CupertinoTextFormFieldRow(
                    controller: _licenseController,
                    prefix: const Icon(CupertinoIcons.number, color: CupertinoColors.systemGrey),
                    placeholder: 'License Plate (e.g. 1234AB)',
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    textCapitalization: TextCapitalization.characters,
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              if (_isLoading)
                const CupertinoActivityIndicator()
              else
                CupertinoButton.filled(
                  onPressed: _saveProfile,
                  child: const Text('Complete Setup'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showVehiclePicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 250,
        color: CupertinoColors.systemBackground,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CupertinoButton(
                  child: const Text('Done'),
                  onPressed: () => Navigator.of(context).pop(),
                )
              ],
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: CupertinoPicker(
                  itemExtent: 32,
                  onSelectedItemChanged: (int index) {
                    setState(() {
                      _vehicleType = ['Car', 'Van', 'Truck', 'Motorcycle'][index];
                    });
                  },
                  children: const [
                    Text('Car'),
                    Text('Van'),
                    Text('Truck'),
                    Text('Motorcycle'),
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
