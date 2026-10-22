import 'package:flutter/material.dart';

import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kSocialHeight = 56;
const double _kSocialIcon = 20;

typedef _Provider = ({String name, String asset});

const List<_Provider> _providers = [
  (name: 'Google', asset: AppImages.gmailImage),
  (name: 'LinkedIn', asset: AppImages.linkedin),
  (name: 'Apple', asset: AppImages.apple),
];

/// "or continue with" divider and the three provider buttons.
class SocialSignInRow extends StatelessWidget {
  const SocialSignInRow({
    super.key,
    required this.onProvider,
    this.dividerLabel = 'or continue with',
  });

  final ValueChanged<String> onProvider;
  final String dividerLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(
                dividerLabel,
                style: AppText.bodySmall.copyWith(fontSize: 12),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final (index, provider) in _providers.indexed) ...[
              if (index > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  button: true,
                  label: 'Continue with ${provider.name}',
                  child: Material(
                    color: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonRadius,
                      side: const BorderSide(color: AppColors.borderStrong),
                    ),
                    child: InkWell(
                      borderRadius: AppRadius.buttonRadius,
                      onTap: () => onProvider(provider.name),
                      child: SizedBox(
                        height: _kSocialHeight,
                        child: Center(
                          child: Image.asset(
                            provider.asset,
                            width: _kSocialIcon,
                            height: _kSocialIcon,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
