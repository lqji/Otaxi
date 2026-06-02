import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/delivery_provider.dart';
import '../../models/delivery_task.dart';
import '../../services/supabase_service.dart';
import 'location_picker_screen.dart';

class CreateDeliveryScreen extends StatefulWidget {
  const CreateDeliveryScreen({super.key});

  @override
  State<CreateDeliveryScreen> createState() => _CreateDeliveryScreenState();
}

class _CreateDeliveryScreenState extends State<CreateDeliveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();
  String _phone = '';
  String _sizeStr = 'Small Box';
  double _weight = 1.0;
  String _instructions = '';

  @override
  void initState() {
    super.initState();
    final profile = SupabaseService.getBusinessProfile();
    if (profile != null && profile['address'] != null) {
      _pickupController.text = profile['address'];
    }
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    super.dispose();
  }

  Future<void> _pickLocation(bool isPickup) async {
    final result = await Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) => LocationPickerScreen(
          title: isPickup ? 'Set Pickup Location' : 'Set Dropoff Location',
        ),
      ),
    );
    if (result != null && result is String) {
      setState(() {
        if (isPickup) {
          _pickupController.text = result;
        } else {
          _dropoffController.text = result;
        }
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final task = DeliveryTask(
        id: 'T-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        pickupAddress: _pickupController.text,
        dropoffAddress: _dropoffController.text,
        recipientPhone: _phone,
        size: ShipmentSize.smallBox, // Simplified for Cupertino
        weightKg: _weight,
        specialInstructions: _instructions,
      );
      context.read<DeliveryProvider>().addTask(task);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Create Delivery'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ),
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 32, left: 16, right: 16, bottom: 8),
                child: Text('LOCATION DETAILS', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
              ),
              CupertinoFormSection.insetGrouped(
                children: [
                  CupertinoTextFormFieldRow(
                    controller: _pickupController,
                    prefix: const Icon(CupertinoIcons.location, color: CupertinoColors.systemGrey),
                    placeholder: 'Pickup Address',
                    readOnly: true,
                    onTap: () => _pickLocation(true),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  CupertinoTextFormFieldRow(
                    controller: _dropoffController,
                    prefix: const Icon(CupertinoIcons.flag, color: CupertinoColors.systemGrey),
                    placeholder: 'Dropoff Address',
                    readOnly: true,
                    onTap: () => _pickLocation(false),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 8),
                child: Text('RECIPIENT & PACKAGE', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
              ),
              CupertinoFormSection.insetGrouped(
                children: [
                  CupertinoTextFormFieldRow(
                    prefix: const Icon(CupertinoIcons.phone, color: CupertinoColors.systemGrey),
                    placeholder: 'Recipient Phone',
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    onSaved: (v) => _phone = v!,
                  ),
                  CupertinoTextFormFieldRow(
                    prefix: const Icon(CupertinoIcons.cube_box, color: CupertinoColors.systemGrey),
                    initialValue: _sizeStr,
                    onSaved: (v) => _sizeStr = v ?? 'Small Box',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
