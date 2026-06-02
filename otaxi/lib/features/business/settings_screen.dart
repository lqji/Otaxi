import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import '../../services/supabase_service.dart';
import '../../providers/delivery_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    // Show confirmation dialog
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
      // Clear Supabase session
      await SupabaseService.signOut();
      
      // Clear provider memory
      context.read<DeliveryProvider>().clearTasks();

      // Route to Splash/Login
      context.go('/onboarding/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = SupabaseService.getBusinessProfile();
    final name = profile != null ? profile['name'] : 'Business HQ';
    final email = SupabaseService.currentUser?.email ?? 'Unknown Email';

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Settings'),
        previousPageTitle: 'Dashboard',
      ),
      child: SafeArea(
        child: ListView(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 32, left: 16, right: 16, bottom: 8),
              child: Text('ACCOUNT', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
            ),
            CupertinoFormSection.insetGrouped(
              children: [
                CupertinoListTile(
                  title: const Text('Name'),
                  additionalInfo: Text(name),
                  leading: const Icon(CupertinoIcons.person_solid, color: CupertinoColors.systemGrey),
                ),
                CupertinoListTile(
                  title: const Text('Email'),
                  additionalInfo: Text(email),
                  leading: const Icon(CupertinoIcons.mail_solid, color: CupertinoColors.systemGrey),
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
