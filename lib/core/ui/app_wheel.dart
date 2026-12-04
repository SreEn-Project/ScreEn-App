import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';

/// 휠 칸 높이 · 휠 높이 (5칸).
const double _itemExtent = 44;
const double _wheelHeight = 220;

/// 나란히 놓은 [AppWheel]들의 틀: 가운데 고른 줄에 초록빛 띠.
class AppWheelRow extends StatelessWidget {
  const AppWheelRow({super.key, required this.wheels});

  final List<Widget> wheels;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _wheelHeight,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: _itemExtent,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppTokens.radiusS),
          ),
        ),
        Row(
          children: [
            for (final (i, wheel) in wheels.indexed) ...[
              if (i > 0) const SizedBox(width: AppTokens.space8),
              Expanded(child: wheel),
            ],
          ],
        ),
      ],
    ),
  );
}

/// 위아래로 굴려 고르는 휠 (시안 "학습 시간" · "연 · 월 고르기").
/// 가운데가 고른 값이고 멀어질수록 작고 흐리다. 칸을 누르면 그 값이 가운데로 온다.
/// [tint]가 색을 주면 그 칸은 그 색으로 그린다 (못 고르는 값 · 기록 있는 달 표시).
class AppWheel extends StatelessWidget {
  const AppWheel({
    super.key,
    required this.controller,
    required this.count,
    required this.selected,
    required this.label,
    required this.onChanged,
    this.unit,
    this.tint,
    this.semanticLabel,
  });

  final FixedExtentScrollController controller;
  final int count;
  final int selected;
  final String Function(int index) label;
  final ValueChanged<int> onChanged;
  final String? unit;
  final Color? Function(int index)? tint;
  final String? semanticLabel;

  void _animateTo(int index) => controller.animateToItem(
    index,
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final wheel = ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: _itemExtent,
      diameterRatio: 100,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: onChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: count,
        builder: (context, i) {
          final distance = (i - selected).abs();
          final color =
              tint?.call(i) ??
              (distance == 0
                  ? colors.onSurface
                  : distance == 1
                  ? colors.onSurfaceVariant
                  : context.tokens.mute);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _animateTo(i),
            child: Center(
              child: Text.rich(
                TextSpan(
                  text: label(i),
                  children: [
                    if (unit != null)
                      TextSpan(
                        text: ' $unit',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: AppType.bodyL,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                  ],
                ),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: distance == 0
                      ? AppType.display
                      : distance == 1
                      ? AppType.heading
                      : AppType.tile,
                  height: 1.2,
                  fontWeight: distance == 0 ? FontWeight.w800 : FontWeight.w500,
                  color: color,
                ),
              ),
            ),
          );
        },
      ),
    );
    if (semanticLabel == null) return wheel;
    String value(int i) => unit == null ? label(i) : '${label(i)} $unit';
    final up = selected + 1 < count;
    final down = selected > 0;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: semanticLabel,
      value: value(selected),
      increasedValue: up ? value(selected + 1) : null,
      decreasedValue: down ? value(selected - 1) : null,
      onIncrease: up ? () => _animateTo(selected + 1) : null,
      onDecrease: down ? () => _animateTo(selected - 1) : null,
      child: wheel,
    );
  }
}
