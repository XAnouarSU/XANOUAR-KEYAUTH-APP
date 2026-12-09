import 'dart:async';
import 'package:app_links/app_links.dart';
import '../app.dart';
import '../config/app_routes.dart';

class DeepLinkService {
  DeepLinkService._();

  static final AppLinks _links = AppLinks();
  static StreamSubscription<Uri>? _sub;

  static void start() {
    _sub?.cancel();
    _sub = _links.uriLinkStream.listen(_handle, onError: (_) {});
    _links.getInitialLink().then((uri) {
      if (uri != null) _handle(uri);
    }).catchError((_) {});
  }

  static Future<void> _handle(Uri uri) async {
    if (uri.scheme != 'xanouarkeyauth' || uri.host != 'auth') return;
    final token = uri.queryParameters['token'];
    if (token == null || token.isEmpty) return;

    final nav = AppServices.navigatorKey.currentState;
    if (nav == null) return;

    await AppServices.session.saveSession('xanouar_admin_session=$token', null);
    try {
      final status = await AppServices.auth.getSessionStatus();
      if (status.authenticated) {
        nav.pushNamedAndRemoveUntil(AppRoutes.dashboard, (_) => false);
      } else {
        await AppServices.session.clear();
      }
    } catch (_) {
      await AppServices.session.clear();
    }
  }
}
