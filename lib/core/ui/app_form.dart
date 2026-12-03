import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';

/// 입력칸 위의 이름 (시안 `.lab`): 12 · 700 초록, 좌우 40 · 위 14 · 아래 6.
class AppFormLabel extends StatelessWidget {
  const AppFormLabel(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(
      AppTokens.formInset,
      14,
      AppTokens.formInset,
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
          fontSize: AppType.caption,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// 아래 고정 바: 흰 면 + 위 선 + 위로 퍼지는 그림자, 여백 12 · 20 · 20 (시안 "만들기 / 저장").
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
        boxShadow: [
          for (final s in context.tokens.barShadow)
            s.copyWith(offset: Offset(s.offset.dx, -s.offset.dy)),
        ],
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}
