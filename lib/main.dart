import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'app/common/app_providers.dart';
import 'config/app_config.dart';
import 'json/common/auth_json.dart';
import 'json/professional/tour_json.dart';
import 'services/api/api_client.dart';
import 'services/common/deep_link_factory.dart';
import 'services/common/download_service.dart';
import 'utils/role_storage.dart';
import 'utils/token_storage.dart';

/// Decoded-image budget: enough for a few screens of cards, small enough to
/// keep memory flat on low-end phones.
const int _kImageCacheMaxEntries = 200;
const int _kImageCacheMaxBytes = 100 * 1024 * 1024;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache
    ..maximumSize = _kImageCacheMaxEntries
    ..maximumSizeBytes = _kImageCacheMaxBytes;
  final orientationFuture = SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);

  final configFuture = AppConfig.load();
  const tokens = TokenStorage();
  const roleStorage = RoleStorage();
  final role = await roleStorage.read();
  final api = ApiClient(tokens: tokens)..role = role;
  final authFuture = AuthJson.load();
  final tourFuture = TourJson.load();
  final tokenFuture = tokens.readAccess(role: role);
  await orientationFuture;
  await configFuture;
  final authData = await authFuture;
  final tourData = await tourFuture;
  final hasToken = await tokenFuture != null;

  final navigatorKey = GlobalKey<NavigatorState>();
  final deepLinks = buildDeepLinkService(navigatorKey);

  runApp(
    MultiProvider(
      providers: buildAppProviders(
        api: api,
        tokens: tokens,
        authData: authData,
        tourData: tourData,
        hasToken: hasToken,
        role: role,
        roleStorage: roleStorage,
      ),
      child: SecondCareersApp(authData: authData, deepLinks: deepLinks, navigatorKey: navigatorKey),
    ),
  );
  // Not needed for the first frame: start once it is on screen.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(deepLinks.start());
    unawaited(DownloadService.instance.handleLaunchTap());
  });
}
