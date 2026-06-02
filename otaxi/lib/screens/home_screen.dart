import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import '../core/design_system.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppTheme.pureWhite,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(CupertinoIcons.cube_box, size: 80, color: AppTheme.primaryAccent),
                    const SizedBox(height: 24),
                    Text(
                      'Rover Logistics',
                      textAlign: TextAlign.center,
                      style: AppTheme.headingStyle.copyWith(fontSize: 36),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'The Enterprise Dispatch Platform',
                      textAlign: TextAlign.center,
                      style: AppTheme.bodyStyle.copyWith(color: CupertinoColors.systemGrey),
                    ),
                    const SizedBox(height: 48),
                    
                    GlassContainer(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CupertinoButton(
                            onPressed: () => context.push('/onboarding/login/business'),
                            color: AppTheme.primaryAccent,
                            borderRadius: BorderRadius.circular(16),
                            child: Text('Business Portal', style: AppTheme.bodyStyle.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 16),
                          CupertinoButton(
                            onPressed: () => context.push('/onboarding/login/driver'),
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(16),
                            child: Text('Driver Terminal', style: AppTheme.bodyStyle.copyWith(color: AppTheme.primaryAccent, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 16),
                          CupertinoButton(
                            onPressed: () => context.push('/onboarding/login/customer'),
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(16),
                            child: Text('Track Package', style: AppTheme.bodyStyle.copyWith(color: AppTheme.primaryAccent, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    CupertinoButton(
                      onPressed: () => context.push('/onboarding/login/admin'),
                      child: Text('Admin Login', style: AppTheme.bodyStyle.copyWith(color: CupertinoColors.systemGrey, fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}