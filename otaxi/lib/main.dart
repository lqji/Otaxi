import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'providers/app_state_provider.dart';
import 'providers/delivery_provider.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Global Error Boundary for UI errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('UI Error caught: ${details.exception}');
  };

  // Global Error Boundary for Async errors
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Async Error caught: $error');
    return true; // Prevent app crash
  };

  try {
    await SupabaseService.init();
  } catch (e) {
    debugPrint("Supabase Init Error: $e");
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        ChangeNotifierProvider(create: (_) => DeliveryProvider()),
      ],
      child: CupertinoApp.router(
        title: 'B2B Delivery Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.cupertinoTheme,
        routerConfig: appRouter,
      ),
    );
  }
}