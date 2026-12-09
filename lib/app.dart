import 'package:flutter/material.dart';
import 'config/app_routes.dart';
import 'core/errors/api_exception.dart';
import 'core/errors/error_mapper.dart';
import 'screens/dashboard_screen.dart';
import 'screens/devices_screen.dart';
import 'screens/free_key_screen.dart';
import 'screens/keys_screen.dart';
import 'screens/login_screen.dart';
import 'screens/logs_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_or_gate_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/external_auth_service.dart';
import 'services/keys_service.dart';
import 'services/license_service.dart';
import 'services/project_status_service.dart';
import 'services/projects_service.dart';
import 'services/session_storage.dart';
import 'services/telemetry_service.dart';
import 'theme/app_theme.dart';

/// Minimal service locator (no extra packages).
class AppServices {
  AppServices._();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final SessionStorage session = SessionStorage();
  static final ApiClient client = ApiClient(session: session);
  static final AuthService auth = AuthService(client: client, storage: session);
  static final ProjectsService projects = ProjectsService(client: client);
  static final KeysService keys = KeysService(client: client);
  static final TelemetryService telemetry = TelemetryService(client: client);
  static final LicenseService license = LicenseService(client: client);
  static final ProjectStatusService projectStatus =
      ProjectStatusService(client: client);
  static final ExternalAuthService externalAuth = ExternalAuthService();

  static Future<void> signOut(BuildContext context) async {
    final nav = Navigator.of(context);
    await auth.logout();
    nav.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  /// Returns true (and redirects to login) when [e] is a 401.
  static bool handleAuthError(BuildContext context, ApiException e) {
    if (!ErrorMapper.isAuthError(e)) return false;
    session.clear();
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
    return true;
  }
}

class XanouarApp extends StatelessWidget {
  const XanouarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XANOUAR KEYAUTH SYSTEM',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      navigatorKey: AppServices.navigatorKey,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashOrGateScreen(),
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.dashboard: (_) => const DashboardScreen(),
        AppRoutes.projects: (_) => const ProjectsScreen(),
        AppRoutes.keys: (_) => const KeysScreen(),
        AppRoutes.devices: (_) => const DevicesScreen(),
        AppRoutes.logs: (_) => const LogsScreen(),
        AppRoutes.freeKey: (_) => const FreeKeyScreen(),
        AppRoutes.settings: (_) => const SettingsScreen(),
      },
    );
  }
}
