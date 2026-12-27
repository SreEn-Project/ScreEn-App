import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import '../../l10n/app_localizations.dart';

/// 광고 자리 (시안 `.adb`): 옅은 면 + 왼쪽 위 "광고" + 가운데 크기 표시. 점선 · 테두리 없음.
/// 광고 연동은 아직 없다 (자리만, UI 전용).
class AppAdSlot extends StatelessWidget {
  const AppAdSlot({super.key, this.size = '320×50', this.height = 56})
    : large = false;

  /// 대형 배너 자리 (시안 "단어장 검색").
  const AppAdSlot.large({super.key})
    : size = '300×250',
      height = 250,
      large = true;

  final bool large;

  final String size;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTokens.radiusButton),
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              large ? l10n.adLargeBanner(size) : l10n.adBanner(size),
              style: text?.copyWith(fontSize: AppType.caption),
            ),
          ),
          Positioned(
            left: 10,
            top: 8,
            child: Text(
              l10n.adLabel,
              style: text?.copyWith(fontSize: AppType.tiny),
            ),
          ),
        ],
      ),
    );
  }
}
