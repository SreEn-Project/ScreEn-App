import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/ui/ui.dart';
import '../features/home/presentation/view_models/service_view_model.dart';
import '../features/models/presentation/widgets/ai_download_prompt_host.dart';
import '../features/permission/presentation/view_models/permission_view_model.dart';
import '../features/service/domain/entities/service_status.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme/app_colors.dart';
import 'theme/app_tokens.dart';

/// 하단 탭(홈 · 단어장 · [번역] · 기록 · 설정) 틀.
/// 가운데 번역 버튼을 누르면 화면이 어두워지고 버블 두 개가 뜬다 (시안 "홈 · 번역 탭 누르면 실행 · 설정 버블"):
/// 번역 실행(실행 중이면 번역 끄기) · 번역 설정. 권한이 빠져 있으면 실행 대신 권한 안내로 보낸다 (FL-02).
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _menuOpen = false;

  void _close() => setState(() => _menuOpen = false);

  void _run() {
    _close();
    final running =
        ref.read(serviceViewModelProvider).value == ServiceStatus.running;
    // 권한 확인 전(로딩)에는 막지 않는다.
    final permissionsMissing =
        ref.read(permissionViewModelProvider).value?.allGranted == false;
    if (permissionsMissing && !running) {
      context.push(AppRoutes.permission);
      return;
    }
    ref.read(serviceViewModelProvider.notifier).toggle();
  }

  void _openSettings() {
    _close();
    context.push(AppRoutes.translateSettings);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shell = widget.shell;
    final running =
        ref.watch(serviceViewModelProvider).value == ServiceStatus.running;

    return AiDownloadPromptHost(
      child: PopScope(
        canPop: !_menuOpen,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && _menuOpen) _close();
        },
        child: Stack(
          children: [
            Positioned.fill(child: shell),
            Positioned.fill(
              child: _BubbleMenu(
                open: _menuOpen,
                onDismiss: _close,
                bubbles: [
                  _Bubble(
                    icon: running ? LucideIcons.square : LucideIcons.play,
                    label: running
                        ? l10n.navTranslateStop
                        : l10n.navTranslateRun,
                    onTap: _run,
                  ),
                  _Bubble(
                    icon: LucideIcons.settings,
                    label: l10n.navTranslateSettings,
                    onTap: _openSettings,
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: AppBottomNav(
                currentIndex: shell.currentIndex,
                onTap: (index) {
                  if (_menuOpen) _close();
                  shell.goBranch(
                    index,
                    initialLocation: index == shell.currentIndex,
                  );
                },
                center: AppNavAction(
                  icon: _menuOpen
                      ? LucideIcons.x
                      : running
                      ? LucideIcons.square
                      : LucideIcons.scanText,
                  label: running ? l10n.navTranslateStop : l10n.navTranslate,
                  active: running,
                  onTap: () => setState(() => _menuOpen = !_menuOpen),
                ),
                items: [
                  AppNavItem(icon: LucideIcons.house, label: l10n.navHome),
                  AppNavItem(
                    icon: LucideIcons.bookOpen,
                    label: l10n.navVocabulary,
                  ),
                  AppNavItem(icon: LucideIcons.history, label: l10n.navHistory),
                  AppNavItem(
                    icon: LucideIcons.settings,
                    label: l10n.navSettings,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble {
  const _Bubble({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// 가운데 번역 버튼 위로 뜨는 버블 두 개 + 탭바 위를 덮는 어두운 막.
/// 왼쪽 버블은 이름표가 왼쪽, 오른쪽 버블은 이름표가 오른쪽 (오버레이 플로팅 버튼 버블과 같은 모양).
class _BubbleMenu extends StatelessWidget {
  const _BubbleMenu({
    required this.open,
    required this.onDismiss,
    required this.bubbles,
  });

  final bool open;
  final VoidCallback onDismiss;
  final List<_Bubble> bubbles;

  static const double _bubbleSize = 52;

  /// 버블 중심이 가운데 버튼 중심에서 좌우로 떨어진 거리 · 탭바 위에서 버블 아래까지 높이.
  static const double _spreadX = 52;
  static const double _liftAboveBar = 60;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final barTop = AppTokens.bottomNavHeight + bottomInset;
    final colors = Theme.of(context).colorScheme;

    return IgnorePointer(
      ignoring: !open,
      child: AnimatedOpacity(
        opacity: open ? 1 : 0,
        duration: const Duration(milliseconds: 160),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cx = constraints.maxWidth / 2;
            final bubbleBottom = barTop + _liftAboveBar;
            return Stack(
              children: [
                // 탭바 위 모서리(20) 뒤까지 덮어 틈이 보이지 않게 한다. 탭바가 그 위에 그려진다.
                Positioned.fill(
                  bottom: barTop - 6 - AppTokens.radiusL,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onDismiss,
                    child: ColoredBox(color: AppColors.scrim),
                  ),
                ),
                for (var i = 0; i < bubbles.length; i++)
                  Positioned(
                    bottom: bubbleBottom,
                    left: i == 0 ? null : cx + _spreadX - _bubbleSize / 2,
                    right: i == 0
                        ? constraints.maxWidth -
                              (cx - _spreadX + _bubbleSize / 2)
                        : null,
                    child: AnimatedScale(
                      scale: open ? 1 : 0.6,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutBack,
                      child: _BubbleButton(
                        bubble: bubbles[i],
                        labelFirst: i == 0,
                        size: _bubbleSize,
                        colors: colors,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BubbleButton extends StatelessWidget {
  const _BubbleButton({
    required this.bubble,
    required this.labelFirst,
    required this.size,
    required this.colors,
  });

  final _Bubble bubble;
  final bool labelFirst;
  final double size;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.surface,
        boxShadow: context.tokens.floatShadow,
      ),
      child: Icon(bubble.icon, size: 22, color: colors.onPrimaryContainer),
    );
    final label = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusButton),
        boxShadow: context.tokens.floatShadow,
      ),
      child: Text(
        bubble.label,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: colors.onSurface,
        ),
      ),
    );
    return Pressable(
      onTap: bubble.onTap,
      scale: 0.94,
      semanticLabel: bubble.label,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: labelFirst
            ? [label, const SizedBox(width: 6), circle]
            : [circle, const SizedBox(width: 6), label],
      ),
    );
  }
}
