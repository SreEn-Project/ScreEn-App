import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/ui/ui.dart';
import '../features/home/presentation/view_models/service_view_model.dart';
import '../features/permission/presentation/view_models/permission_view_model.dart';
import '../features/service/domain/entities/service_status.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';

/// 하단 탭(홈 · 단어장 · [번역] · 기록 · 설정) 틀. 가운데 번역 버튼이 번역 서비스를 켜고 끈다.
/// 권한이 빠져 있으면 켜는 대신 권한 안내로 보낸다 (FL-02).
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final running =
        ref.watch(serviceViewModelProvider).value == ServiceStatus.running;
    // 권한 확인 전(로딩)에는 막지 않는다.
    final permissionsMissing =
        ref.watch(permissionViewModelProvider).value?.allGranted == false;

    return Stack(
      children: [
        Positioned.fill(child: shell),
        Align(
          alignment: Alignment.bottomCenter,
          child: AppBottomNav(
            currentIndex: shell.currentIndex,
            onTap: (index) => shell.goBranch(
              index,
              initialLocation: index == shell.currentIndex,
            ),
            center: AppNavAction(
              icon: running ? LucideIcons.square : LucideIcons.scanText,
              label: running ? l10n.navTranslateStop : l10n.navTranslate,
              active: running,
              onTap: () {
                if (permissionsMissing && !running) {
                  context.push(AppRoutes.permission);
                  return;
                }
                ref.read(serviceViewModelProvider.notifier).toggle();
              },
            ),
            items: [
              AppNavItem(icon: LucideIcons.house, label: l10n.navHome),
              AppNavItem(icon: LucideIcons.bookOpen, label: l10n.navVocabulary),
              AppNavItem(icon: LucideIcons.history, label: l10n.navHistory),
              AppNavItem(icon: LucideIcons.settings, label: l10n.navSettings),
            ],
          ),
        ),
      ],
    );
  }
}
