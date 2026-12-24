import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'app_section.dart';
import 'app_setting_row.dart';

/// 아래 시트의 제목 (시안 `.sh .tt`): 17 · 800 + 설명 12.
class AppSheetTitle extends StatelessWidget {
  const AppSheetTitle(this.title, {super.key, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.pagePadding,
        0,
        AppTokens.pagePadding,
        AppTokens.space12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: AppType.appBar,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 6),
            Text(
              hint!,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: AppType.caption,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 목록 줄에서 고르는 시트의 몸통: 마지막 줄 아래에 따로 여백을 두지 않고 기기 아래 안전 영역만 비운다.
class AppChoiceSheetBody extends StatelessWidget {
  const AppChoiceSheetBody({super.key, required this.children});

  /// 제목([AppSheetTitle])과 고르는 줄([AppSheetChoices]).
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

/// 시트의 고르는 줄 묶음: 고른 줄은 연한 초록 바탕. [radio]면 오른쪽에 동그란 표시를 둔다.
class AppSheetChoices<T> extends StatelessWidget {
  const AppSheetChoices({
    super.key,
    required this.values,
    required this.selected,
    required this.title,
    required this.onSelected,
    this.hint,
    this.radio = false,
  });

  final List<T> values;
  final T selected;
  final String Function(T) title;
  final String? Function(T)? hint;
  final ValueChanged<T> onSelected;
  final bool radio;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppTileGroup(
      children: [
        for (final v in values)
          ColoredBox(
            color: v == selected ? colors.primaryContainer : Colors.transparent,
            child: Semantics(
              selected: v == selected,
              child: AppSettingRow(
                title: title(v),
                subtitle: hint?.call(v),
                trailing: radio
                    ? AppRadioDot(selected: v == selected)
                    : const SizedBox.shrink(),
                onTap: () => onSelected(v),
              ),
            ),
          ),
      ],
    );
  }
}

/// 동그란 선택 표시 (시안 `.rd`): 고르면 초록 원 + 체크, 아니면 빈 고리. 24.
class AppRadioDot extends StatelessWidget {
  const AppRadioDot({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? colors.tertiary : null,
        border: selected
            ? null
            : Border.all(color: colors.surfaceContainerHighest, width: 2),
      ),
      child: selected
          ? Icon(LucideIcons.check, size: 15, color: colors.onTertiary)
          : null,
    );
  }
}

/// 플로팅 버튼 미리보기 (시안 `.pv`): 어두운 다른 앱 화면 위 오른쪽에 [size] 지름 · [opacity] 불투명도의 버튼.
class AppFloatingPreview extends StatelessWidget {
  const AppFloatingPreview({
    super.key,
    required this.size,
    required this.opacity,
  });

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppTokens.pagePadding),
      decoration: BoxDecoration(
        color: AppTokens.hostScreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppTokens.floatingFill,
            shape: BoxShape.circle,
          ),
          child: Icon(
            LucideIcons.scanText,
            size: size * 0.46,
            color: AppTokens.floatingInk,
          ),
        ),
      ),
    );
  }
}
