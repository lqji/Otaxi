import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import '../../services/supabase_service.dart';

class DriverSettingsScreen extends StatelessWidget {
  const DriverSettingsScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final shouldLogout = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out securely?'),
        actions: [
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log Out'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (shouldLogout == true && context.mounted) {
      await SupabaseService.signOut();
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = SupabaseService.getDriverProfile();
    final name = profile?['name'] ?? 'Driver';
    final vehicle = profile?['vehicle_type'] ?? 'Unknown Vehicle';
    final plate = profile?['license_plate'] ?? 'Unknown Plate';

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Driver Profile'),
        previousPageTitle: 'Back',
      ),
      child: SafeArea(
        child: ListView(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 32, left: 16, right: 16, bottom: 8),
              child: Text('DRIVER INFO', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
            ),
            CupertinoFormSection.insetGrouped(
              children: [
                CupertinoListTile(
                  title: const Text('Name'),
                  additionalInfo: Text(name),
                  leading: const Icon(CupertinoIcons.person_solid, color: CupertinoColors.systemGrey),
                ),
                CupertinoListTile(
                  title: const Text('Vehicle'),
                  additionalInfo: Text(vehicle),
                  leading: const Icon(CupertinoIcons.car_detailed, color: CupertinoColors.systemGrey),
                ),
                CupertinoListTile(
                  title: const Text('License Plate'),
                  additionalInfo: Text(plate),
                  leading: const Icon(CupertinoIcons.number_square, color: CupertinoColors.systemGrey),
                ),
              ],
            ),

            const Padding(
              padding: EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 8),
              child: Text('SECURITY', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
            ),
            CupertinoFormSection.insetGrouped(
              children: [
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => _logout(context),
                  child: const CupertinoListTile(
                    title: Text('Secure Log Out', style: TextStyle(color: CupertinoColors.destructiveRed)),
                    leading: Icon(CupertinoIcons.square_arrow_right, color: CupertinoColors.destructiveRed),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
