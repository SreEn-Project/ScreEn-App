import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'app_card.dart';
import 'pressable.dart';

/// 섹션 띠 높이 (시안 44).
const double _bandHeight = 44;

/// 화면 끝까지 닿는 섹션 띠 (리디자인 #188): 회녹색 바탕 + 위아래 가는 선 + 초록 작은 제목.
/// 오른쪽에 "전체 보기" 같은 [trailing]을 둘 수 있다. 화면 좌우 여백 밖으로 넓힌다.
class AppSectionBand extends StatelessWidget {
  const AppSectionBand(
    this.title, {
    super.key,
    this.count,
    this.trailing,
    this.onTap,
  });

  final String title;

  /// 제목 옆 회색 보통 굵기 글자 ("3개").
  final String? count;
  final Widget? trailing;

  /// 띠 전체를 눌러 접기 · 펴기 같은 동작을 할 때.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final band = Container(
      height: _bandHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.pagePadding),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        border: Border.symmetric(horizontal: BorderSide(color: colors.outline)),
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
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
              style: theme.textTheme.labelMedium?.copyWith(
                fontSize: AppType.caption,
                color: colors.primary,
                fontWeight: FontWeight.w700,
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

/// 화면 끝까지 닿는 tile 묶음 (리디자인 #188): 행 사이 구분선, 묶음 전체가 짧은 그림자로 떠 보인다.
/// [elevated]가 false면 흰 바탕에 붙는다 (구분선만).
class AppTileGroup extends StatelessWidget {
  const AppTileGroup({super.key, required this.children, this.elevated = true});

  final List<Widget> children;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: elevated ? tileShadow(context) : null,
        border: elevated && context.tokens.usesBorders
            ? Border.symmetric(horizontal: BorderSide(color: colors.outline))
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Container(height: 1, color: colors.outlineVariant),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// 수채화 파스텔 카드 (리디자인 #188): 그라데이션 면 + 같은 계열 색 그림자, 모서리 16.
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
        gradient: style.surface,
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
