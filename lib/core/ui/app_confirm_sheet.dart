import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_tokens.dart';
import '../../app/theme/app_type.dart';
import 'pressable.dart';

/// 확인창 (시안 `.dlg`): 좌우 28 · 모서리 22 흰 창 + 제목 18 + (선택) 설명 14 + 버튼 2개(48).
/// 왼쪽이 취소(회녹색 선), 오른쪽이 확인(초록 면, [destructive]면 빨간 면). 확인하면 true.
/// 되돌릴 수 없는 일에만 쓴다. 되돌릴 수 있는 삭제는 [AppToast]의 되돌리기로 처리한다.
Future<bool> showAppConfirm(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) async {
  final confirmed = await showAppDialog<bool>(
    context,
    barrierLabel: cancelLabel,
    builder: (dialogContext) => AppDialogFrame(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
      onCancel: () => Navigator.of(dialogContext).pop(false),
      onConfirm: () => Navigator.of(dialogContext).pop(true),
    ),
  );
  return confirmed ?? false;
}

/// 가운데 창을 띄운다: 어두운 막 + 살짝 커지며 나타남. 모양은 [AppDialogFrame].
Future<T?> showAppDialog<T>(
  BuildContext context, {
  required String barrierLabel,
  required WidgetBuilder builder,
}) => showGeneralDialog<T>(
  context: context,
  useRootNavigator: true,
  barrierDismissible: true,
  barrierLabel: barrierLabel,
  barrierColor: AppColors.scrim,
  transitionDuration: const Duration(milliseconds: 180),
  transitionBuilder: (context, animation, _, child) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOut);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween(begin: 0.96, end: 1.0).animate(curved),
        child: child,
      ),
    );
  },
  pageBuilder: (dialogContext, _, _) => builder(dialogContext),
);

/// 가운데 창 틀 (시안 `.dlg`): 제목 + (선택) 설명 · 내용 + 취소 / 확인.
class AppDialogFrame extends StatelessWidget {
  const AppDialogFrame({
    super.key,
    required this.title,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.onCancel,
    required this.onConfirm,
    this.message,
    this.child,
    this.destructive = false,
  });

  /// 설명 아래, 버튼 위의 내용.
  final Widget? child;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  final String title;
  final String? message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;
    Widget button(
      String label,
      VoidCallback onTap, {
      Color? face,
      Color? ink,
    }) => Expanded(
      child: Pressable(
        onTap: onTap,
        semanticLabel: label,
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: face,
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
            border: face == null
                ? Border.all(color: quietLineColor(colors), width: 1.5)
                : null,
          ),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: AppType.bodyL,
              fontWeight: FontWeight.w700,
              color: ink ?? colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: tokens.usesBorders
                      ? Border.all(color: colors.outline)
                      : null,
                  boxShadow: tokens.floatShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: AppType.tile,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        message!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: AppType.bodyL,
                          color: bodyInkColor(colors),
                          height: 1.6,
                        ),
                      ),
                    ],
                    if (child != null) ...[
                      const SizedBox(height: AppTokens.space16),
                      child!,
                    ],
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        button(cancelLabel, onCancel),
                        const SizedBox(width: 10),
                        button(
                          confirmLabel,
                          onConfirm,
                          face: destructive ? colors.error : tokens.accentFill,
                          ink: destructive ? colors.onError : colors.surface,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
