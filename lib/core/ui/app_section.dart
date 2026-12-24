import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'pressable.dart';

/// 구역 제목 (2026-12-24 시안 `.sbn`): 띠를 깔지 않고 여백과 회색 글자로 나눈다.
/// 왼쪽은 구역 묶음 안쪽 글자에 맞춰 24. 오른쪽에 "전체 보기" 같은 [trailing]을 둘 수 있다.
/// 이름은 예전 띠 때문에 남아 있다.
class AppSectionBand extends StatelessWidget {
  const AppSectionBand(
    this.title, {
    super.key,
    this.count,
    this.trailing,
    this.onTap,
    this.first = false,
  });

  final String title;

  /// 제목 옆 회색 보통 굵기 글자 ("3개").
  final String? count;
  final Widget? trailing;

  /// 제목 전체를 눌러 접기 · 펴기 같은 동작을 할 때.
  final VoidCallback? onTap;

  /// 화면 맨 위 첫 구역이면 위 여백을 줄인다.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final band = Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.pagePadding + AppTokens.space4,
        first ? AppTokens.space8 : AppTokens.space24,
        AppTokens.pagePadding + AppTokens.space4,
        AppTokens.space8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: title,
                children: [
                  if (count != null)
                    TextSpan(
                      text: ' $count',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                ],
              ),
              style: theme.textTheme.labelMedium?.copyWith(
                fontSize: AppType.body,
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
    if (onTap == null) return band;
    return Pressable(onTap: onTap, scale: 1, child: band);
  }
}

/// 행 묶음 (2026-12-24 시안 `.gcard`): 옅은 면(surface2) 하나에 모서리 20, 그림자 · 테두리 없음.
/// 행 사이에는 안쪽으로 들어간 얇은 선 하나. 화면 좌우 20에 맞춘다([inset]).
/// 부모에 이미 좌우 여백이 있으면 `inset: false`.
class AppTileGroup extends StatelessWidget {
  const AppTileGroup({super.key, required this.children, this.inset = true});

  final List<Widget> children;
  final bool inset;

  /// 묶음 모서리.
  static const double radius = 20;

  /// 행 사이 선의 좌우 들여쓰기.
  static const double dividerInset = AppTokens.space16;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: inset ? AppTokens.pagePadding : 0,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: ColoredBox(
          color: colors.surfaceContainer,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: dividerInset,
                    ),
                    child: Container(height: 1, color: colors.outline),
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// [AppTileGroup]과 같은 모양의 긴 목록: 보이는 줄만 그린다. `CustomScrollView` 안에서 쓴다.
class AppTileSliver extends StatelessWidget {
  const AppTileSliver({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const corner = Radius.circular(AppTileGroup.radius);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.pagePadding),
      sliver: SliverList.builder(
        itemCount: itemCount,
        itemBuilder: (context, i) {
          final first = i == 0;
          final last = i == itemCount - 1;
          final row = ColoredBox(
            color: colors.surfaceContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!first)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTileGroup.dividerInset,
                    ),
                    child: Container(height: 1, color: colors.outline),
                  ),
                itemBuilder(context, i),
              ],
            ),
          );
          if (!first && !last) return row;
          return ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: first ? corner : Radius.zero,
              bottom: last ? corner : Radius.zero,
            ),
            child: row,
          );
        },
      ),
    );
  }
}

/// 파스텔 카드: 옅은 한 색 면 + 옅은 회색 그림자(색 번짐 없음), 모서리 16.
/// 홈 바로가기 · 학습 방식 카드처럼 눌러서 들어가는 덩어리에 쓴다.
class AppPastelCard extends StatelessWidget {
  const AppPastelCard({
    super.key,
    required this.pastel,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppTokens.space16),
    this.selected = false,
    this.radius = AppTokens.radiusCard,
  });

  final AppPastel pastel;
  final double radius;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// 고른 카드: primary 2dp 테두리.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = context.tokens.pastel(pastel);
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: style.tile,
        borderRadius: BorderRadius.circular(radius),
        border: selected ? Border.all(color: colors.primary, width: 2) : null,
        boxShadow: style.shadow,
      ),
      child: child,
    );
    if (onTap == null) return card;
    return Pressable(onTap: onTap, scale: 0.97, child: card);
  }
}
