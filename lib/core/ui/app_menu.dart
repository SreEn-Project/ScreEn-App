import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'pressable.dart';

/// 팝업 메뉴 한 줄 (시안 "단어장 메뉴 (popup)" · "단어 옵션 (more_vert)").
class AppMenuItem<T> {
  const AppMenuItem({
    required this.value,
    required this.label,
    this.trailing,
    this.destructive = false,
  });

  final T value;
  final String label;

  /// 오른쪽에 초록 작은 글자로 보이는 현재 값 (예: 정렬 "최신순").
  final String? trailing;

  /// 빨간 글자 (삭제).
  final bool destructive;
}

/// [anchor] 근처(보통 ⋮ 버튼)에 흰 카드 메뉴를 띄우고 고른 값을 돌려준다.
/// 시트 대신 쓴다: 막은 어둡지 않고, 바깥을 누르면 닫힌다.
/// 폭 224 · 모서리 14 · 안 여백 6 · 줄 높이 44(모서리 10) · 글자 14, 아이콘 없음.
Future<T?> showAppMenu<T>(
  BuildContext context, {
  required BuildContext anchor,
  required List<AppMenuItem<T>> items,
  double width = 224,
}) {
  final box = anchor.findRenderObject() as RenderBox;
  final overlay =
      Overlay.of(context, rootOverlay: true).context.findRenderObject()
          as RenderBox;
  final origin = box.localToGlobal(Offset.zero, ancestor: overlay);
  final screen = overlay.size;
  // 버튼 오른쪽 끝에 맞추고, 화면 밖으로 나가지 않게 한다.
  final right = (screen.width - (origin.dx + box.size.width)).clamp(
    AppTokens.space12,
    screen.width,
  );
  final top = origin.dy + box.size.height + AppTokens.space4;

  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 120),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
    pageBuilder: (menuContext, _, _) {
      final theme = Theme.of(menuContext);
      final colors = theme.colorScheme;
      final tokens = menuContext.tokens;
      return Stack(
        children: [
          Positioned(
            top: top,
            right: right,
            width: width,
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppTokens.radiusButton),
                  border: Border.all(color: colors.outline),
                  boxShadow: tokens.floatShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in items)
                      Pressable(
                        onTap: () => Navigator.of(menuContext).pop(item.value),
                        scale: 1,
                        semanticLabel: item.label,
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.space12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: AppType.bodyL,
                                    fontWeight: FontWeight.w600,
                                    color: item.destructive
                                        ? colors.error
                                        : colors.onSurface,
                                  ),
                                ),
                              ),
                              if (item.trailing != null)
                                Text(
                                  item.trailing!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: AppType.caption,
                                    fontWeight: FontWeight.w500,
                                    color: colors.primary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
