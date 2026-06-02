import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

class BusinessSetupScreen extends StatefulWidget {
  const BusinessSetupScreen({super.key});

  @override
  State<BusinessSetupScreen> createState() => _BusinessSetupScreenState();
}

class _BusinessSetupScreenState extends State<BusinessSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _phone = '';
  // Hardcoded for now per user request
  final String _type = 'Small Business';

  void _next() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      // Concatenate country code
      final fullPhone = '+968 $_phone';
      
      context.push('/onboarding/location', extra: {
        'name': _name,
        'phone': fullPhone,
        'type': _type,
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Business Setup'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _next,
          child: const Text('Next'),
        ),
      ),
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 32, left: 16, right: 16, bottom: 8),
                child: Text(
                  'BUSINESS DETAILS',
                  style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13),
                ),
              ),
              CupertinoFormSection.insetGrouped(
                children: [
                  CupertinoTextFormFieldRow(
                    prefix: const Text('Name'),
                    placeholder: 'Acme Corp',
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    onSaved: (v) => _name = v!.trim(),
                  ),
                  CupertinoTextFormFieldRow(
                    prefix: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Phone'),
                        SizedBox(width: 32),
                        Text('+968', style: TextStyle(color: CupertinoColors.systemGrey)),
                      ],
                    ),
                    placeholder: ' 9XXXXXXX',
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    onSaved: (v) => _phone = v!.trim(),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 8),
                child: Text(
                  'BUSINESS TYPE',
                  style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13),
                ),
              ),
              CupertinoFormSection.insetGrouped(
                children: [
                  CupertinoTextFormFieldRow(
                    prefix: const Text('Category'),
                    initialValue: _type,
                    readOnly: true,
                    style: const TextStyle(color: CupertinoColors.systemGrey),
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
