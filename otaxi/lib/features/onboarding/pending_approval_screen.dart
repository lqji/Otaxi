import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import '../../services/supabase_service.dart';

class PendingApprovalScreen extends StatelessWidget {
  const PendingApprovalScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await SupabaseService.signOut();
    if (context.mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(CupertinoIcons.lock_shield_fill, size: 100, color: CupertinoColors.systemOrange),
                const SizedBox(height: 32),
                const Text(
                  'Account Pending',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Your profile is currently under review by an administrator. You will gain full access to the platform once approved.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 16, height: 1.5),
                ),
                const SizedBox(height: 48),
                CupertinoButton.filled(
                  onPressed: () {
                    // Try to re-check auth by going to splash
                    context.go('/');
                  },
                  child: const Text('Check Status Again'),
                ),
                const SizedBox(height: 16),
                CupertinoButton(
                  onPressed: () => _logout(context),
                  child: const Text('Log Out', style: TextStyle(color: CupertinoColors.destructiveRed)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
