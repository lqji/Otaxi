import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import '../../services/supabase_service.dart';
import '../../core/error_handler.dart';
import '../../core/ui_utils.dart';
import '../../core/design_system.dart';

class LoginScreen extends StatefulWidget {
  final String role;
  const LoginScreen({super.key, this.role = 'business'});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  bool _isLoading = false;

  Future<void> _authenticate() async {
    setState(() => _isLoading = true);

    try {
      if (_isSignUp) {
        await SupabaseService.signUp(_emailController.text.trim(), _passwordController.text);
      } else {
        await SupabaseService.signIn(_emailController.text.trim(), _passwordController.text);
      }
      
      if (mounted) {
        if (widget.role == 'driver') {
          context.go('/onboarding/driver_setup');
        } else if (widget.role == 'admin') {
          context.go('/admin'); // Fixed route to point to /admin instead of /
        } else if (widget.role == 'customer') {
          context.go('/onboarding/customer_setup');
        } else {
          context.go('/onboarding/business_type');
        }
      }
    } catch (e) {
      if (mounted) {
        final friendlyMsg = ErrorHandler.mapException(e);
        UIUtils.showCupertinoErrorDialog(context, 'Authentication Failed', friendlyMsg);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppTheme.pureWhite,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: AppTheme.pureWhite.withOpacity(0.9),
        middle: Text(_isSignUp ? 'Create Account' : 'Login', style: TextStyle(color: AppTheme.primaryAccent)),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.back, color: AppTheme.primaryAccent),
          onPressed: () => context.pop(),
        ),
      ),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: GlassContainer(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(CupertinoIcons.lock_shield_fill, size: 64, color: AppTheme.primaryAccent),
                  const SizedBox(height: 24),
                  Text(
                    _isSignUp ? 'Secure Registration' : 'Welcome Back',
                    textAlign: TextAlign.center,
                    style: AppTheme.headingStyle.copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Role: ${widget.role.toUpperCase()}',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyStyle.copyWith(color: CupertinoColors.systemGrey, letterSpacing: 2),
                  ),
                  const SizedBox(height: 32),
                  
                  CupertinoTextField(
                    controller: _emailController,
                    prefix: const Padding(padding: EdgeInsets.only(left: 16), child: Icon(CupertinoIcons.mail, color: CupertinoColors.systemGrey)),
                    placeholder: 'Email Address',
                    placeholderStyle: const TextStyle(color: CupertinoColors.systemGrey),
                    style: TextStyle(color: AppTheme.primaryDark),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.primaryLight, borderRadius: BorderRadius.circular(12)),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  CupertinoTextField(
                    controller: _passwordController,
                    prefix: const Padding(padding: EdgeInsets.only(left: 16), child: Icon(CupertinoIcons.lock, color: CupertinoColors.systemGrey)),
                    placeholder: 'Password',
                    placeholderStyle: const TextStyle(color: CupertinoColors.systemGrey),
                    style: TextStyle(color: AppTheme.primaryDark),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.primaryLight, borderRadius: BorderRadius.circular(12)),
                    obscureText: true,
                  ),
                  const SizedBox(height: 32),
                  
                  if (_isLoading)
                    const Center(child: CupertinoActivityIndicator())
                  else
                    CupertinoButton.filled(
                      onPressed: _authenticate,
                      borderRadius: BorderRadius.circular(12),
                      child: Text(_isSignUp ? 'Sign Up' : 'Secure Login', style: AppTheme.bodyStyle.copyWith(color: AppTheme.pureWhite, fontWeight: FontWeight.bold)),
                    ),
                  const SizedBox(height: 16),
                  CupertinoButton(
                    onPressed: () => setState(() => _isSignUp = !_isSignUp),
                    child: Text(
                      _isSignUp ? 'Already have an account? Login' : 'Need an account? Sign Up',
                      style: AppTheme.bodyStyle.copyWith(color: CupertinoColors.systemBlue),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
