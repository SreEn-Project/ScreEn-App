import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'pressable.dart';

/// 구역 이름 줄 (시안 `.sec`): 왼쪽 초록 작은 제목(13 굵게) + 오른쪽 초록 작은 동작(12).
class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.title, {
    super.key,
    this.actionLabel,
    this.onAction,
    this.leadingAction,
    this.small = false,
  });

  /// 제목 12 + 동작은 회색 (시안 "단어장" · "단어장 검색"). 기본은 홈의 13 + 초록 동작.
  final bool small;

  /// 동작 글자 앞에 두는 위젯 (내 단어장의 "+").
  final Widget? leadingAction;

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: small ? AppType.caption : AppType.body,
              fontWeight: FontWeight.w700,
              color: primary,
            ),
          ),
        ),
        ?leadingAction,
        if (actionLabel != null)
          Pressable(
            onTap: onAction,
            semanticLabel: actionLabel,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.space12,
                AppTokens.space4,
                0,
                AppTokens.space4,
              ),
              child: Text(
                actionLabel!,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: AppType.caption,
                  color: small ? theme.colorScheme.onSurfaceVariant : primary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
