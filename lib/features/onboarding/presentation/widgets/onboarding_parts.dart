import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// 온보딩 화면들의 좌우 여백.
const onboardingSide = EdgeInsets.symmetric(horizontal: AppTokens.space24);

/// 온보딩 맨 위 줄 (시안 `.top`): 왼쪽 뒤로가기, 오른쪽 회색 "건너뛰기".
class OnboardingTop extends StatelessWidget {
  const OnboardingTop({super.key, this.onBack, this.onSkip});

  final VoidCallback? onBack;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppTokens.space12,
          right: AppTokens.space24,
        ),
        child: Row(
          children: [
            if (onBack != null)
              AppIconButton(
                icon: LucideIcons.chevronLeft,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                plain: true,
                size: 44,
                onPressed: onBack,
              ),
            const Spacer(),
            if (onSkip != null)
              Pressable(
                onTap: onSkip,
                semanticLabel: l10n.commonSkip,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    l10n.commonSkip,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: AppType.bodyL,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 큰 제목(한 단어 초록) + 회색 설명 (시안 `.hd`).
class OnboardingHeading extends StatelessWidget {
  const OnboardingHeading({
    super.key,
    required this.title,
    required this.highlight,
    required this.body,
  });

  final String title;
  final String highlight;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: onboardingSide,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AccentTitle(
            text: title,
            highlight: highlight,
            style: theme.textTheme.headlineLarge?.copyWith(
              fontSize: AppType.headline,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            body,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: AppType.bodyL,
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}

/// 온보딩 맨 아래 버튼 영역 (좌우 24 · 아래 28).
class OnboardingBottom extends StatelessWidget {
  const OnboardingBottom({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppTokens.space24,
      AppTokens.space12,
      AppTokens.space24,
      28,
    ),
    child: child,
  );
}
