import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import '../../services/supabase_service.dart';
import '../../core/design_system.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  final LocalAuthentication auth = LocalAuthentication();
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.elasticOut));
    _animController.forward();
    
    _checkSession();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(seconds: 2));
    
    if (SupabaseService.currentUser != null) {
      await SupabaseService.fetchMyProfile();
      final aProfile = SupabaseService.getAdminProfile();
      final cProfile = SupabaseService.getCustomerProfile();
      final bProfile = SupabaseService.getBusinessProfile();
      final dProfile = SupabaseService.getDriverProfile();
      
      if (mounted) {
        if (aProfile != null) {
          context.go('/admin');
        } else if (cProfile != null) {
          context.go('/customer');
        } else if (bProfile != null) {
          if (bProfile['status'] != 'approved') {
            context.go('/onboarding/pending');
          } else {
            context.go('/business');
          }
        } else if (dProfile != null) {
          if (dProfile['status'] != 'approved') {
            context.go('/onboarding/pending');
          } else {
            bool authenticated = false;
            try {
              final canAuthenticate = await auth.canCheckBiometrics || await auth.isDeviceSupported();
              if (canAuthenticate) {
                authenticated = await auth.authenticate(
                  localizedReason: 'Verify identity to access driver terminal.',
                );
              } else {
                authenticated = true; 
              }
            } catch (e) {
              authenticated = true; 
            }

            if (authenticated) {
              context.go('/driver');
            } else {
              await SupabaseService.signOut();
              context.go('/home');
            }
          }
        } else {
          await SupabaseService.signOut();
          context.go('/home');
        }
      }
    } else {
      if (mounted) {
        context.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.black,
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnim,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.primaryAccent.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primaryAccent.withOpacity(0.5), width: 2),
                ),
                child: const Icon(CupertinoIcons.cube_box, size: 64, color: AppTheme.primaryAccent),
              ),
              const SizedBox(height: 24),
              Text('ROVER', style: AppTheme.headingStyle.copyWith(color: CupertinoColors.white, letterSpacing: 4)),
            ],
          ),
        ),
      ),
    );
  }
}
