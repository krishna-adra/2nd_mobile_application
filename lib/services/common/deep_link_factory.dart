import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../config/app_config.dart';
import '../../store/common/role_store.dart';
import '../../store/common/session_store.dart';
import '../../utils/external_link.dart';
import '../../utils/toast.dart';
import '../../utils/url_crypto.dart';
import 'deep_link_parser.dart';
import 'deep_link_service.dart';
import 'shared_link_resolver.dart';

/// Builds the app's [DeepLinkService] from [AppConfig]. The stores are read
/// from the navigator's context, so the service can be created before the
/// widget tree and works as soon as the first screen is up.
DeepLinkService buildDeepLinkService(GlobalKey<NavigatorState> navigatorKey) {
  BuildContext? context() => navigatorKey.currentContext;
  final secret = AppConfig.cryptoSecretKey;
  final parser = DeepLinkParser(
    shareHost: Uri.parse(AppConfig.shareBaseUrl).host,
    scheme: AppConfig.deepLinkScheme,
    crypto: secret.isEmpty ? null : UrlCrypto(secret),
  );
  return DeepLinkService(
    navigatorKey: navigatorKey,
    parser: parser,
    resolver: SharedLinkResolver(shareBaseUrl: AppConfig.shareBaseUrl),
    isSignedIn: () => context()?.read<SessionStore>().isSignedIn ?? false,
    currentRole: () => context()!.read<RoleStore>().role,
    showMessage: (message) {
      final ctx = context();
      if (ctx != null) showToast(ctx, message);
    },
    openExternal: (url) {
      final ctx = context();
      if (ctx != null) openUrl(ctx, url);
    },
  );
}
