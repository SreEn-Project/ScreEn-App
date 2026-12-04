import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import 'pressable.dart';
import '../../app/theme/app_type.dart';

class AppNavItem {
  const AppNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// 탭 사이 가운데에 튀어나온 동그란 동작 버튼 (시안: 번역 실행).
class AppNavAction {
  const AppNavAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// 켜진 상태(번역 실행 중)면 아래 글자를 굵은 초록으로.
  final bool active;
}

/// 화면 아래에 붙은 하단 탭바 (시안): 흰 면 + 위 모서리 20 + 위쪽 선 + 위로 퍼지는 그림자, 높이 72.
/// 고른 탭은 아이콘 · 글자 초록 + 위쪽 짧은 초록 막대. [center]가 있으면 탭 가운데에
/// 초록 원 버튼이 바 위로 튀어나온다.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.center,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final AppNavAction? center;

  static const double _fabSize = 60;
  static const double _fabLift = 26;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;

    Widget tab(int i) {
      final on = i == currentIndex;
      final color = on ? colors.primary : colors.onSurfaceVariant;
      return Expanded(
        child: Pressable(
          onTap: () => onTap(i),
          scale: 0.92,
          semanticLabel: items[i].label,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: on ? 30 : 0,
                  height: 3,
                  decoration: BoxDecoration(
                    color: tokens.accentFill,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(3),
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(items[i].icon, size: 22, color: color),
                  const SizedBox(height: 5),
                  Text(
                    items[i].label,
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: AppType.micro,
                      color: color,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    Widget centerSlot(AppNavAction action) => Expanded(
      child: Pressable(
        onTap: action.onTap,
        scale: 0.94,
        semanticLabel: action.label,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              action.label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: AppType.micro,
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    final half = center == null ? items.length : (items.length / 2).ceil();
    final bar = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusL),
        ),
        border: Border(top: BorderSide(color: barLineColor(colors))),
        boxShadow: [
          for (final s in tokens.barShadow)
            s.copyWith(offset: Offset(s.offset.dx, -s.offset.dy)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppTokens.bottomNavHeight - 6,
          child: Row(
            children: [
              for (var i = 0; i < half; i++) tab(i),
              if (center != null) centerSlot(center!),
              for (var i = half; i < items.length; i++) tab(i),
            ],
          ),
        ),
      ),
    );
    if (center == null) return bar;

    final action = center!;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        bar,
        Positioned(
          top: -_fabLift,
          child: Pressable(
            onTap: action.onTap,
            scale: 0.94,
            semanticLabel: action.label,
            child: Container(
              width: _fabSize,
              height: _fabSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tokens.accentFill,
                border: Border.all(color: colors.surface, width: 5),
                boxShadow: tokens.cardShadow,
              ),
              child: Icon(action.icon, size: 26, color: colors.onTertiary),
            ),
          ),
        ),
      ],
    );
  }
}
