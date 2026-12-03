import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';

/// 메시지 성격. 색은 토큰에서 정한다:
/// info = 회녹색 면 · success = 연한 초록 면 · warning = 경고 면 · error = 위험 면.
enum AppMessageKind { info, success, warning, error }

extension AppMessageKindStyle on AppMessageKind {
  IconData get icon => switch (this) {
    AppMessageKind.info => Symbols.info_rounded,
    AppMessageKind.success => Symbols.check_circle_rounded,
    AppMessageKind.warning => Symbols.warning_rounded,
    AppMessageKind.error => Symbols.error_rounded,
  };

  Color background(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return switch (this) {
      AppMessageKind.info => colors.surfaceContainer,
      AppMessageKind.success => colors.primaryContainer,
      AppMessageKind.warning => context.tokens.warnBg,
      AppMessageKind.error => colors.errorContainer,
    };
  }

  Color foreground(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return switch (this) {
      AppMessageKind.info => colors.onSurface,
      AppMessageKind.success => colors.onPrimaryContainer,
      AppMessageKind.warning => context.tokens.warn,
      AppMessageKind.error => colors.onErrorContainer,
    };
  }
}

/// 화면 안에 계속 보이는 안내 띠 (시안 "AppNotice"): 성격별 연한 면 + 같은 계열 글자, 모서리 8.
/// [title]을 주면 굵은 제목 + 아래 설명 두 줄 구성. 테두리 · 그림자 없음.
class AppNotice extends StatelessWidget {
  const AppNotice(
    this.message, {
    super.key,
    this.kind = AppMessageKind.info,
    this.title,
  });

  const AppNotice.error(this.message, {super.key, this.title})
    : kind = AppMessageKind.error;

  const AppNotice.success(this.message, {super.key, this.title})
    : kind = AppMessageKind.success;

  const AppNotice.warning(this.message, {super.key, this.title})
    : kind = AppMessageKind.warning;

  final String message;
  final AppMessageKind kind;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = kind.foreground(context);
    final body = theme.textTheme.bodySmall?.copyWith(
      fontSize: AppType.caption,
      height: 1.5,
      color: foreground,
    );

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: kind.background(context),
          borderRadius: BorderRadius.circular(AppTokens.radiusXs),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Text(
                title!,
                style: body?.copyWith(
                  fontSize: AppType.body,
                  fontWeight: FontWeight.w700,
                ),
              ),
            Text(message, style: body),
          ],
        ),
      ),
    );
  }
}
