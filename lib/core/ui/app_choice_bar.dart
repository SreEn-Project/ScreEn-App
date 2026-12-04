import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'pressable.dart';

/// 같은 너비의 네모 선택지를 한 줄로 둔다 (시안 "문의 종류"): 높이 44 · 모서리 12, 고른 것은 초록 면.
class AppChoiceBar<T> extends StatelessWidget {
  const AppChoiceBar({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        for (final (i, value) in values.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              selected: value == selected,
              button: true,
              child: Pressable(
                onTap: () => onChanged(value),
                scale: 0.95,
                child: Container(
                  height: 44,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: value == selected ? colors.primary : colors.surface,
                    border: Border.all(
                      color: value == selected
                          ? colors.primary
                          : colors.outline,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label(value),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: AppType.body,
                        fontWeight: FontWeight.w700,
                        color: value == selected
                            ? colors.onPrimary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
