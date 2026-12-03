import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/app_permissions.dart';
import '../view_models/permission_view_model.dart';
import '../../../../app/theme/app_type.dart';

/// 권한 안내 (S-02, FL-02). 다른 앱 위에 표시 · 알림 권한을 확인하고 요청한다.
/// 시스템 설정에서 앱으로 돌아오면 다시 확인한다. 둘 다 허용해야 계속할 수 있다.
class PermissionScreen extends ConsumerStatefulWidget {
  const PermissionScreen({super.key});

  @override
  ConsumerState<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends ConsumerState<PermissionScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(permissionViewModelProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final permissions =
        ref.watch(permissionViewModelProvider).value ??
        const AppPermissions(overlay: false, notification: false);
    final viewModel = ref.read(permissionViewModelProvider.notifier);
    final allAllowed = permissions.allGranted;

    return AppPage(
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!allAllowed) ...[
            Text(
              l10n.permissionPending,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
          ],
          AppButton(
            label: l10n.permissionContinue,
            onPressed: allAllowed
                ? () => context.go(AppRoutes.onboardingGoal)
                : null,
          ),
        ],
      ),
      children: [
        const SizedBox(height: 40),
        AccentTitle(
          text: l10n.permissionTitle,
          highlight: l10n.permissionHighlight,
          style: theme.textTheme.headlineLarge,
        ),
        const SizedBox(height: 12),
        Text(
          l10n.permissionBody,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        _PermissionCard(
          icon: Symbols.layers_rounded,
          pastel: AppPastel.mint,
          title: l10n.permissionOverlayTitle,
          body: l10n.permissionOverlayBody,
          allowed: permissions.overlay,
          actionLabel: l10n.commonOpenSettings,
          onAction: viewModel.requestOverlay,
        ),
        const AppDivider(indent: 0),
        _PermissionCard(
          icon: Symbols.notifications_rounded,
          pastel: AppPastel.peach,
          title: l10n.permissionNotificationTitle,
          body: l10n.permissionNotificationBody,
          allowed: permissions.notification,
          // 두 번 거부해 팝업이 막혔으면 앱 설정으로 보낸다.
          actionLabel: permissions.notificationBlocked
              ? l10n.commonOpenSettings
              : l10n.permissionAllow,
          onAction: viewModel.requestNotification,
        ),
      ],
    );
  }
}

/// 권한 한 줄 (새 시안 "온보딩 · 권한"): 파스텔 네모 아이콘 + 이름 · 설명 + 오른쪽 알약 버튼(허용 / 허용됨).
class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.pastel,
    required this.title,
    required this.body,
    required this.allowed,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final AppPastel pastel;
  final String title;
  final String body;
  final bool allowed;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;
    final style = tokens.pastel(pastel);

    final pill = Pressable(
      onTap: allowed ? null : onAction,
      semanticLabel: allowed ? l10n.commonAllowed : actionLabel,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          color: allowed ? colors.primaryContainer : tokens.accentFill,
        ),
        child: Text(
          allowed ? l10n.commonAllowed : actionLabel,
          style: theme.textTheme.labelLarge?.copyWith(
            fontSize: AppType.body,
            fontWeight: FontWeight.w700,
            color: allowed ? colors.onPrimaryContainer : colors.onTertiary,
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: style.surface,
              borderRadius: BorderRadius.circular(AppTokens.radiusS),
            ),
            child: Icon(icon, size: 22, color: style.text),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: AppType.title,
                  ),
                ),
                const SizedBox(height: 3),
                Text(body, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          pill,
        ],
      ),
    );
  }
}
