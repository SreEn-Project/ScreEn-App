import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'app_more_link.dart';

/// 구역 이름 줄 (2026-12-24 시안 `.sec`): 왼쪽 검정 제목(17 굵게) + 오른쪽 회색 작은 동작(13). 초록은 쓰지 않는다.
class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.title, {
    super.key,
    this.actionLabel,
    this.onAction,
    this.leadingAction,
    this.small = false,
    this.headline = false,
    this.chevron = true,
  });

  /// 화면 맨 위 큰 제목 (홈 "학습 기록" 22 · 800).
  final bool headline;

  /// 동작 뒤에 › 를 붙인다 (다른 화면으로 갈 때).
  final bool chevron;

  /// 제목을 회색 13으로 줄인다 (시안 "단어장" · "단어장 검색"). 기본은 검정 17.
  final bool small;

  /// 동작 글자 앞에 두는 위젯 (내 단어장의 "+").
  final Widget? leadingAction;

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: headline
                  ? AppType.heading + 2
                  : small
                  ? AppType.body
                  : AppType.appBar,
              fontWeight: headline ? FontWeight.w800 : FontWeight.w700,
              color: small ? colors.onSurfaceVariant : colors.onSurface,
            ),
          ),
        ),
        ?leadingAction,
        if (actionLabel != null)
          AppMoreLink(
            actionLabel!,
            onTap: onAction,
            color: colors.onSurfaceVariant,
            weight: FontWeight.w500,
            chevron: chevron,
            padding: const EdgeInsets.fromLTRB(
              AppTokens.space12,
              AppTokens.space4,
              0,
              AppTokens.space4,
            ),
          ),
      ],
    );
  }
}
