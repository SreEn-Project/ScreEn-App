import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import '../../l10n/app_localizations.dart';

/// 광고 자리 (시안 `.adb`): 점선 상자 + 왼쪽 위 "광고" + 가운데 크기 표시.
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
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _DashedBox(
                context.tokens.mute,
                colors.surfaceContainerLow,
              ),
              child: Center(
                child: Text(
                  large ? l10n.adLargeBanner(size) : l10n.adBanner(size),
                  style: text?.copyWith(fontSize: AppType.caption),
                ),
              ),
            ),
          ),
          Positioned(
            left: AppTokens.space8,
            top: -8,
            child: ColoredBox(
              color: colors.surface,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  l10n.adLabel,
                  style: text?.copyWith(fontSize: AppType.tiny),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBox extends CustomPainter {
  const _DashedBox(this.line, this.fill);

  final Color line;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(AppTokens.radiusS),
    );
    canvas.drawRRect(box, Paint()..color = fill);
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in (Path()..addRRect(box)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBox old) => old.line != line || old.fill != fill;
}
