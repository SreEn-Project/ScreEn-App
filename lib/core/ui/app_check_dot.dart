import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_tokens.dart';

/// 고른 것 표시: 초록 동그라미 + 흰 체크 (시안 `.bd` · `.mck`).
/// [size]가 20이면 흰 테두리를 둘러 파스텔 네모 모서리에 얹는다.
class AppCheckDot extends StatelessWidget {
  const AppCheckDot({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.tokens.accentFill,
        border: size <= 20 ? Border.all(color: colors.surface, width: 2) : null,
      ),
      child: Icon(
        LucideIcons.check,
        size: size <= 20 ? 11 : 14,
        color: colors.onTertiary,
      ),
    );
  }
}
