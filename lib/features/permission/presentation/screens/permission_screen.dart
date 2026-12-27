import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/app_permissions.dart';
import '../view_models/permission_view_model.dart';
import '../../../../app/theme/app_type.dart';
import '../../../onboarding/presentation/widgets/onboarding_parts.dart';

/// 권한 안내 (S-02, FL-02, 시안 "OnboardPerm"). 다른 앱 위에 표시 · 알림 권한을 확인하고 요청한다.
/// 시스템 설정에서 앱으로 돌아오면 다시 확인한다. 다른 앱 위에 표시를 허용해야 계속할 수 있다.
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
    // 다른 앱 위에 표시만 필수. 알림은 없어도 번역은 된다.
    final ready = permissions.overlay;
    // 앱 안에서(번역 버튼) 들어온 경우에는 돌아가고, 첫 실행이면 온보딩 흐름을 잇는다.
    final inApp = GoRouter.of(context).canPop();
    void next() => inApp ? context.pop() : context.go(AppRoutes.onboardingGoal);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OnboardingTop(
              onBack: () => inApp
                  ? context.pop()
                  : context.go('${AppRoutes.onboarding}?step=language'),
              onSkip: next,
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  OnboardingHeading(
                    title: l10n.permissionTitle,
                    highlight: l10n.permissionHighlight,
                    body: l10n.permissionBody,
                  ),
                  const SizedBox(height: 18),
                  AppTileGroup(
                    children: [
                      _PermissionRow(
                        icon: LucideIcons.copy,
                        pastel: AppPastel.mint,
                        title: l10n.permissionOverlayTitle,
                        body: l10n.permissionOverlayBody,
                        allowed: permissions.overlay,
                        actionLabel: l10n.permissionAllow,
                        onAction: viewModel.requestOverlay,
                      ),
                      _PermissionRow(
                        icon: LucideIcons.bell,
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
                      _PermissionRow(
                        icon: LucideIcons.scan,
                        pastel: AppPastel.sky,
                        title: l10n.permissionCaptureTitle,
                        body: l10n.permissionCaptureBody,
                        allowed: false,
                        actionLabel: l10n.permissionCaptureAction,
                        onAction: () =>
                            AppToast.show(context, l10n.permissionNote),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.space24,
                      18,
                      AppTokens.space24,
                      0,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'i',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: AppType.caption,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppTokens.space8),
                        Expanded(
                          child: Text(
                            l10n.permissionNote,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: AppType.caption,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            OnboardingBottom(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!ready) ...[
                    Text(
                      l10n.permissionPending,
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppTokens.space12),
                  ],
                  AppButton(
                    label: l10n.permissionContinue,
                    height: AppTokens.largeButtonHeight,
                    onPressed: ready ? next : null,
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

/// 권한 한 줄 (시안 "OnboardPerm" `.pr`): 파스텔 네모 아이콘 + 이름 · 설명 + 알약 버튼(허용 / 허용됨).
class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.rowPaddingH,
        vertical: AppTokens.space16,
      ),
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
