import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'pressable.dart';

/// 늘릴 수 있는 입력 묶음 (단어의 뜻들): 한 카드 안에 [children]을 구분선으로 나누고, 마지막 줄이 "+ [addLabel]".
class AppFieldGroup extends StatelessWidget {
  const AppFieldGroup({
    super.key,
    required this.children,
    required this.addLabel,
    required this.onAdd,
  });

  final List<Widget> children;
  final String addLabel;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(AppTokens.radiusL);
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: radius,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final child in children) ...[
            Padding(
              padding: const EdgeInsets.all(AppTokens.space12),
              child: FieldGroupScope(child: child),
            ),
            Container(height: 1, color: colors.outlineVariant),
          ],
          Pressable(
            onTap: onAdd,
            scale: 1,
            semanticLabel: addLabel,
            child: SizedBox(
              height: 48,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.plus, size: 16, color: colors.primary),
                  const SizedBox(width: 6),
                  Text(
                    addLabel,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: AppType.bodyL,
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// [AppFieldGroup] 안임을 알린다: 묶음 면과 입력칸 면이 같은 색이라 안쪽 칸을 흰 면으로 바꾼다.
class FieldGroupScope extends InheritedWidget {
  const FieldGroupScope({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FieldGroupScope>() != null;

  @override
  bool updateShouldNotify(FieldGroupScope oldWidget) => false;
}
