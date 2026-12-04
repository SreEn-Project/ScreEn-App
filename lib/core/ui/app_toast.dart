import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_tokens.dart';
import 'app_notice.dart';
import 'pressable.dart';
import '../../app/theme/app_type.dart';

/// 잠깐 떴다 사라지는 한 줄 결과 메시지 (시안 "토스트 · 확인창 · 로딩").
/// 어두운 면 + 흰 글자 + 성격별 색 네모 아이콘, 모서리 8. 하단에서 올라와 2.5초 뒤 사라진다.
/// 되돌릴 수 있는 삭제는 확인창 대신 [actionLabel](되돌리기)을 붙여 띄운다.
/// 한 번에 하나만 뜨고, 새로 띄우면 이전 것을 바꾼다. SnackBar는 쓰지 않는다.
class AppToast {
  AppToast._();

  static OverlayEntry? _entry;
  static Timer? _timer;

  static const Duration _visible = Duration(milliseconds: 2500);

  /// 하단 탭바 위로 띄운다.
  static void show(
    BuildContext context,
    String message, {
    AppMessageKind kind = AppMessageKind.success,
    String? actionLabel,
    VoidCallback? onAction,
    bool showIcon = true,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    dismiss();
    final entry = OverlayEntry(
      builder: (_) => _ToastView(
        message: message,
        kind: kind,
        showIcon: showIcon && actionLabel == null,
        actionLabel: actionLabel,
        onAction: onAction == null
            ? null
            : () {
                dismiss();
                onAction();
              },
      ),
    );
    _entry = entry;
    overlay.insert(entry);
    _timer = Timer(_visible, dismiss);
  }

  static void dismiss() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry?.dispose();
    _entry = null;
  }
}

class _ToastView extends StatelessWidget {
  const _ToastView({
    required this.message,
    required this.kind,
    required this.showIcon,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final AppMessageKind kind;
  final bool showIcon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final media = MediaQuery.of(context);
    final text = theme.textTheme.bodyMedium?.copyWith(
      color: AppColors.lightBackground,
      fontSize: AppType.bodyL,
      fontWeight: FontWeight.w600,
    );

    final toast = Container(
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.toast,
        borderRadius: BorderRadius.circular(AppTokens.radiusXs),
        boxShadow: tokens.floatShadow,
      ),
      child: Row(
        children: [
          if (showIcon) ...[
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: kind.toastColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                kind.toastIcon,
                size: 14,
                weight: 700,
                color: AppColors.lightBackground,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              message,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text,
            ),
          ),
          if (actionLabel != null)
            Pressable(
              onTap: onAction,
              semanticLabel: actionLabel,
              child: Padding(
                padding: const EdgeInsets.only(left: AppTokens.space12),
                child: Text(
                  actionLabel!,
                  style: text?.copyWith(
                    color: AppColors.toastAction,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return Positioned(
      left: AppTokens.pagePadding,
      right: AppTokens.pagePadding,
      bottom:
          media.viewInsets.bottom +
          media.padding.bottom +
          AppTokens.bottomNavSpace,
      child: IgnorePointer(
        ignoring: actionLabel == null,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 16),
              child: child,
            ),
          ),
          child: Semantics(
            liveRegion: true,
            child: Material(type: MaterialType.transparency, child: toast),
          ),
        ),
      ),
    );
  }
}

extension on AppMessageKind {
  Color get toastColor => switch (this) {
    AppMessageKind.success => AppColors.toastSuccess,
    AppMessageKind.error => AppColors.toastError,
    AppMessageKind.info || AppMessageKind.warning => AppColors.toastInfo,
  };

  IconData get toastIcon => switch (this) {
    AppMessageKind.success => Symbols.check_rounded,
    AppMessageKind.error => Symbols.close_rounded,
    AppMessageKind.info ||
    AppMessageKind.warning => Symbols.priority_high_rounded,
  };
}
