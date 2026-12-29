import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../stylesheet/app_text.dart';

/// "Version 1.0.1 (42)": the version name and build number the installed app
/// was built with (`--build-name` / `--build-number`; the release pipeline sets
/// them from the git tag and the run number). Renders nothing until the
/// platform answers or when it cannot (e.g. in widget tests).
class AppVersionLabel extends StatefulWidget {
  const AppVersionLabel({super.key, this.load = PackageInfo.fromPlatform});

  /// Replaceable in tests.
  final Future<PackageInfo> Function() load;

  /// The text shown for [info]; the build number is left out when it is empty.
  static String format(PackageInfo info) {
    final build = info.buildNumber.trim();
    return build.isEmpty
        ? 'Version ${info.version}'
        : 'Version ${info.version} ($build)';
  }

  @override
  State<AppVersionLabel> createState() => _AppVersionLabelState();
}

class _AppVersionLabelState extends State<AppVersionLabel> {
  late final Future<PackageInfo> _info = widget.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;
        if (info == null) return const SizedBox.shrink();
        return Text(
          AppVersionLabel.format(info),
          key: const Key('app_version_label'),
          textAlign: TextAlign.center,
          style: AppText.bodySmall,
        );
      },
    );
  }
}
