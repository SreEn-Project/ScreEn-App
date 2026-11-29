import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_tokens.dart';
import 'app_button.dart';

/// 확인창 (시안 "showAppConfirm"): 가운데 흰 창(모서리 12) + 제목 + (선택) 설명 + 버튼 2개.
/// 왼쪽이 취소(연한 면), 오른쪽이 확인(초록 면, [destructive]면 빨간 면). 확인하면 true.
/// 되돌릴 수 없는 일에만 쓴다. 되돌릴 수 있는 삭제는 [AppToast]의 되돌리기로 처리한다.
Future<bool> showAppConfirm(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) async {
  final confirmed = await showGeneralDialog<bool>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: cancelLabel,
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
    pageBuilder: (dialogContext, _, _) => _ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
    ),
  );
  return confirmed ?? false;
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
  });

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
    void close(bool value) => Navigator.of(context).pop(value);

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppTokens.radiusS),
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
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        message!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.55,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppTokens.space16),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton.tonal(
                            label: cancelLabel,
                            height: 44,
                            onPressed: () => close(false),
                          ),
                        ),
                        const SizedBox(width: AppTokens.space8),
                        Expanded(
                          child: destructive
                              ? AppButton.danger(
                                  label: confirmLabel,
                                  height: 44,
                                  onPressed: () => close(true),
                                )
                              : AppButton(
                                  label: confirmLabel,
                                  height: 44,
                                  onPressed: () => close(true),
                                ),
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
