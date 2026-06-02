import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import '../screens/home_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/onboarding/login_screen.dart';
import '../features/onboarding/business_setup_screen.dart';
import '../features/onboarding/driver_setup_screen.dart';
import '../features/onboarding/pending_approval_screen.dart';
import '../features/admin/admin_dashboard_screen.dart';
import '../features/driver/inspection_screen.dart';
import '../features/onboarding/location_setup_screen.dart';
import '../features/legal/privacy_policy_screen.dart';
import '../features/business/business_dashboard_screen.dart';
import '../features/customer/customer_dashboard_screen.dart';
import '../features/onboarding/customer_setup_screen.dart';
import '../features/driver/driver_task_list_screen.dart';
import '../features/business/create_delivery_screen.dart';
import '../features/business/fleet_tracking_map_screen.dart';
import '../features/business/settings_screen.dart';
import '../features/driver/active_delivery_map_screen.dart';
import '../features/driver/proof_of_delivery_screen.dart';
import '../features/driver/driver_settings_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => const CupertinoPage(child: SplashScreen()),
    ),
    GoRoute(
      path: '/home',
      pageBuilder: (context, state) => const CupertinoPage(child: HomeScreen()),
    ),
    GoRoute(
      path: '/onboarding/login/:role',
      pageBuilder: (context, state) {
        final role = state.pathParameters['role'] ?? 'business';
        return CupertinoPage(child: LoginScreen(role: role));
      },
    ),
    GoRoute(
      path: '/privacy',
      pageBuilder: (context, state) => const CupertinoPage(child: PrivacyPolicyScreen()),
    ),
    GoRoute(
      path: '/onboarding/business_type',
      pageBuilder: (context, state) => const CupertinoPage(child: BusinessSetupScreen()),
    ),
    GoRoute(
      path: '/onboarding/driver_setup',
      pageBuilder: (context, state) => const CupertinoPage(child: DriverSetupScreen()),
    ),
    GoRoute(
      path: '/onboarding/customer_setup',
      pageBuilder: (context, state) => const CupertinoPage(child: CustomerSetupScreen()),
    ),
    GoRoute(
      path: '/onboarding/pending',
      pageBuilder: (context, state) => const CupertinoPage(child: PendingApprovalScreen()),
    ),
    GoRoute(
      path: '/admin',
      pageBuilder: (context, state) => const CupertinoPage(child: AdminDashboardScreen()),
    ),
    GoRoute(
      path: '/onboarding/location',
      pageBuilder: (context, state) {
        final data = state.extra as Map<String, dynamic>? ?? {};
        return CupertinoPage(child: LocationSetupScreen(businessData: data));
      },
    ),
    GoRoute(
      path: '/business',
      pageBuilder: (context, state) => const CupertinoPage(child: BusinessDashboardScreen()),
      routes: [
        GoRoute(
          path: 'driver_setup',
          pageBuilder: (context, state) => const CupertinoPage(child: FleetTrackingMapScreen()),
        ),
        GoRoute(
          path: 'settings',
          pageBuilder: (context, state) => const CupertinoPage(child: SettingsScreen()),
        ),
        GoRoute(
          path: 'create',
          pageBuilder: (context, state) => const CupertinoPage(child: CreateDeliveryScreen()),
        ),
        GoRoute(
          path: 'tracking',
          pageBuilder: (context, state) => const CupertinoPage(child: FleetTrackingMapScreen()),
        ),
      ]
    ),
    GoRoute(
      path: '/driver',
      pageBuilder: (context, state) => const CupertinoPage(child: InspectionScreen()),
      routes: [
        GoRoute(
          path: 'dashboard',
          pageBuilder: (context, state) => const CupertinoPage(child: DriverTaskListScreen()),
        ),
        GoRoute(
          path: 'task/:taskId',
          pageBuilder: (context, state) {
            final taskId = state.pathParameters['taskId']!;
            return CupertinoPage(child: ActiveDeliveryMapScreen(taskId: taskId));
          },
          routes: [
            GoRoute(
              path: 'pod',
              pageBuilder: (context, state) {
                final taskId = state.pathParameters['taskId']!;
                return CupertinoPage(child: ProofOfDeliveryScreen(taskId: taskId));
              },
            ),
          ]
        ),
        GoRoute(
          path: 'settings',
          pageBuilder: (context, state) => const CupertinoPage(child: DriverSettingsScreen()),
        ),
      ]
    ),
    GoRoute(
      path: '/customer',
      pageBuilder: (context, state) => const CupertinoPage(child: CustomerDashboardScreen()),
    ),
  ],
);
