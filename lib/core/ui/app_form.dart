import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';

/// 입력칸 위의 이름 (시안 `.lab`): 13 · 600 회색, 좌우 24 · 위 16 · 아래 6.
class AppFormLabel extends StatelessWidget {
  const AppFormLabel(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(
      AppTokens.formInset + AppTokens.space4,
      16,
      AppTokens.formInset + AppTokens.space4,
      6,
    ),
  });

  final String text;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: padding,
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          fontSize: AppType.body,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// 아래 고정 바: 흰 면 + 위 얇은 선 하나(그림자 없음), 여백 12 · 20 · 20 (시안 "만들기 / 저장").
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.pagePadding,
        AppTokens.space12,
        AppTokens.pagePadding,
        AppTokens.pagePadding,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: barLineColor(colors))),
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}
