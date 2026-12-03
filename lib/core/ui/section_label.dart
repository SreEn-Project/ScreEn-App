import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'pressable.dart';

/// 구역 이름 줄 (시안 `.sec`): 왼쪽 초록 작은 제목(13 굵게) + 오른쪽 초록 작은 동작(12).
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.title, {super.key, this.actionLabel, this.onAction});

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
              fontSize: AppType.body,
              fontWeight: FontWeight.w700,
              color: primary,
            ),
          ),
        ),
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
                  color: primary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
