import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import '../../services/supabase_service.dart';

class CustomerSetupScreen extends StatefulWidget {
  const CustomerSetupScreen({super.key});

  @override
  State<CustomerSetupScreen> createState() => _CustomerSetupScreenState();
}

class _CustomerSetupScreenState extends State<CustomerSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _phone = '';
  bool _isLoading = false;

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      try {
        await SupabaseService.client.from('customer_profiles').upsert({
          'id': SupabaseService.currentUser!.id,
          'name': _name,
          'phone': _phone,
          'email': SupabaseService.currentUser!.email,
        });

        if (mounted) {
          context.go('/customer');
        }
      } catch (e) {
        if (mounted) {
          showCupertinoDialog(
            context: context,
            builder: (ctx) => CupertinoAlertDialog(
              title: const Text('Error'),
              content: Text(e.toString()),
              actions: [CupertinoDialogAction(child: const Text('OK'), onPressed: () => Navigator.pop(ctx))],
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Customer Profile'),
      ),
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 32),
              const Icon(CupertinoIcons.profile_circled, size: 80, color: CupertinoColors.systemIndigo),
              const SizedBox(height: 24),
              const Text(
                'Complete Profile',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              CupertinoFormSection.insetGrouped(
                children: [
                  CupertinoTextFormFieldRow(
                    prefix: const Text('Name'),
                    placeholder: 'John Doe',
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    onSaved: (v) => _name = v!.trim(),
                  ),
                  CupertinoTextFormFieldRow(
                    prefix: const Text('Phone'),
                    placeholder: '+1234567890',
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    onSaved: (v) => _phone = v!.trim(),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              if (_isLoading)
                const CupertinoActivityIndicator()
              else
                CupertinoButton.filled(
                  onPressed: _submit,
                  child: const Text('Save & Continue'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
