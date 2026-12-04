import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_tokens.dart';
import 'app_icon_button.dart';
import '../../app/theme/app_type.dart';

/// 화면 맨 위 바 (새 시안 `.abar`): 높이 64 · 흰 바탕 · 아래 가는 선 + 옅은 그림자.
/// 왼쪽에 뒤로가기(‹), 그 옆에 제목(17 · 굵게, 왼쪽 정렬), 오른쪽 끝에 [trailing].
/// [showBack]이 true이고 [leading]이 없으면 돌아갈 곳이 있을 때 뒤로가기를 넣는다.
/// 그림자가 본문 위에 보이도록 [AppHeaderColumn] 맨 위에 둔다.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.count,
    this.leading,
    this.trailing,
    this.showBack = true,
    this.large = false,
  }) : content = null;

  /// 제목 없이 흰 바만 (시안 "홈" · "설정"의 맨 위).
  const AppHeader.blank({super.key})
    : title = '',
      count = null,
      leading = null,
      trailing = null,
      showBack = false,
      large = false,
      content = const SizedBox.shrink();

  /// 제목 대신 [content](예: 검색 칸)를 바 안에 넣는다 (시안 "단어장": 검색 칸이 바).
  const AppHeader.custom({super.key, required Widget this.content})
    : title = '',
      count = null,
      leading = null,
      trailing = null,
      showBack = false,
      large = false;

  final String title;

  /// 제목 옆 작은 회색 숫자 (시안 "전체 단어 460").
  final int? count;
  final Widget? leading;
  final Widget? trailing;
  final bool showBack;

  /// 예전 큰 제목 헤더용. 새 시안은 모든 화면이 같은 바라서 모양에는 영향이 없다.
  final bool large;

  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final canPop = GoRouter.maybeOf(context)?.canPop() ?? false;
    final start =
        leading ??
        (showBack && canPop
            ? AppIconButton(
                icon: LucideIcons.chevronLeft,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                plain: true,
                size: 44,
                onPressed: () => context.pop(),
              )
            : null);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: barLineColor(colors))),
        boxShadow: context.tokens.barShadow,
      ),
      child: SizedBox(
        height: AppTokens.headerHeight,
        child: content != null
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.pagePadding,
                  vertical: 8,
                ),
                child: Center(child: content),
              )
            : Padding(
                padding: EdgeInsets.only(
                  left: start == null ? AppTokens.pagePadding : 8,
                  right: 8,
                ),
                child: Row(
                  children: [
                    if (start != null) ...[start, const SizedBox(width: 4)],
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: title,
                          children: [
                            if (count != null)
                              TextSpan(
                                text: '  $count',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: AppType.caption,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: AppType.appBar,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    ?trailing,
                  ],
                ),
              ),
      ),
    );
  }
}

/// [AppHeader]를 맨 위에 두는 세로 배치. 일반 Column과 같지만 아래 자식부터 그려서
/// 헤더의 그림자가 본문(스크롤 목록) 위에 보인다.
class AppHeaderColumn extends Flex {
  const AppHeaderColumn({
    super.key,
    super.mainAxisAlignment,
    super.mainAxisSize,
    super.crossAxisAlignment,
    super.children,
  }) : super(direction: Axis.vertical);

  @override
  RenderFlex createRenderObject(BuildContext context) => _TopLastFlex(
    direction: direction,
    mainAxisAlignment: mainAxisAlignment,
    mainAxisSize: mainAxisSize,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: getEffectiveTextDirection(context),
    verticalDirection: verticalDirection,
  );
}

class _TopLastFlex extends RenderFlex {
  _TopLastFlex({
    required super.direction,
    required super.mainAxisAlignment,
    required super.mainAxisSize,
    required super.crossAxisAlignment,
    super.textDirection,
    required super.verticalDirection,
  });

  @override
  void paint(PaintingContext context, Offset offset) {
    var child = lastChild;
    while (child != null) {
      final data = child.parentData! as FlexParentData;
      context.paintChild(child, data.offset + offset);
      child = data.previousSibling;
    }
  }
}
