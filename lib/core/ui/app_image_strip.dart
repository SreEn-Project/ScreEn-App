import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_tokens.dart';
import 'pressable.dart';

/// 붙인 사진의 미리보기 타일 한 줄: 타일마다 오른쪽 위 × 로 빼고, [onAdd]가 있으면 끝에 + 타일을 둔다.
/// 타일 폭은 [slots]칸에 맞춰 나눈다.
class AppImageStrip extends StatelessWidget {
  const AppImageStrip({
    super.key,
    required this.images,
    required this.slots,
    required this.onRemove,
    required this.removeLabel,
    required this.addLabel,
    this.onAdd,
  });

  final List<ImageProvider> images;
  final int slots;
  final ValueChanged<int> onRemove;
  final String removeLabel;
  final String addLabel;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const gap = 10.0;
    final radius = BorderRadius.circular(AppTokens.radiusCard);
    final frame = BoxDecoration(
      borderRadius: radius,
      border: Border.all(color: colors.outlineVariant),
      color: colors.surfaceContainerHighest,
    );

    Widget picture(int index) => Stack(
      fit: StackFit.expand,
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: colors.outlineVariant),
          ),
          decoration: frame,
          child: Image(
            image: images[index],
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                Icon(LucideIcons.image, color: colors.onSurfaceVariant),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: Semantics(
            button: true,
            label: removeLabel,
            child: Pressable(
              onTap: () => onRemove(index),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.inverseSurface,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Icon(
                      LucideIcons.x,
                      size: 14,
                      color: colors.onInverseSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    final add = onAdd == null
        ? null
        : Semantics(
            button: true,
            label: addLabel,
            child: Pressable(
              onTap: onAdd!,
              child: Container(
                decoration: frame,
                child: Icon(LucideIcons.plus, color: colors.primary),
              ),
            ),
          );

    final tiles = [for (var i = 0; i < images.length; i++) picture(i), ?add];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.pagePadding,
        vertical: AppTokens.space12,
      ),
      child: Row(
        children: [
          for (var i = 0; i < slots; i++) ...[
            if (i > 0) const SizedBox(width: gap),
            Expanded(
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: i < tiles.length ? tiles[i] : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
