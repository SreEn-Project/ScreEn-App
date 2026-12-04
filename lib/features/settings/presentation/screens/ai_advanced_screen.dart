import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/ai_options_view_model.dart';
import '../view_models/api_key_pin_view_model.dart';
import '../widgets/ai_options_section.dart';
import '../widgets/pin_sheets.dart';

/// AI 번역 고급 설정: 데이터 전송 고지 · 키 접근 PIN(NA-13) · 말투 · 용어집(FL-11).
/// 시안에 없는 기능이라 "외부 AI 키" 아래 한 줄로 들어온다. PIN이 켜져 있으면 풀어야 설정이 보인다.
class AiAdvancedScreen extends ConsumerWidget {
  const AiAdvancedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final options = ref.watch(aiOptionsViewModelProvider).value;
    final ageConfirmed = options?.ageConfirmed ?? false;
    final pinState = ref.watch(apiKeyPinViewModelProvider).value;
    final pinEnabled = pinState?.enabled ?? false;
    // PIN 상태를 읽기 전에도 잠긴 것처럼 둔다.
    final locked = pinState == null || (pinState.enabled && !pinState.unlocked);

    return Scaffold(
      body: SafeArea(
        child: AppHeaderColumn(
          children: [
            AppHeader(title: l10n.aiAdvancedRow),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTokens.pagePadding),
                children: [
                  const AiNoticeCard(),
                  const SizedBox(height: AppTokens.sectionGap),
                  if (!ageConfirmed)
                    AppNotice(l10n.aiAgeNeeded)
                  else if (locked)
                    _LockedCard(
                      onUnlock: () => showPinUnlockSheet(context, ref),
                      onForgot: () => forgotPin(context, ref),
                    )
                  else ...[
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppTokens.cardListPaddingV,
                      ),
                      child: Column(
                        children: [
                          AppListTile(
                            title: l10n.apiKeyPinTitle,
                            subtitle: l10n.apiKeyPinDetail,
                            trailing: AppSwitch(
                              value: pinEnabled,
                              onChanged: (on) => on
                                  ? enablePin(context, ref)
                                  : disablePin(context, ref),
                            ),
                          ),
                          if (pinEnabled)
                            AppListTile(
                              title: l10n.apiKeyPinChange,
                              onTap: () => changePin(context, ref),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTokens.sectionGap),
                    AiOptionsSection(options: options!),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// PIN이 켜져 있고 아직 풀지 않았을 때 보이는 카드.
class _LockedCard extends StatelessWidget {
  const _LockedCard({required this.onUnlock, required this.onForgot});

  final VoidCallback onUnlock;
  final VoidCallback onForgot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.apiKeyLockedTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppTokens.space8),
          Text(l10n.apiKeyLockedBody, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppTokens.space16),
          AppButton(label: l10n.apiKeyUnlock, onPressed: onUnlock),
          Center(
            child: AppButton.text(
              label: l10n.apiKeyPinForgot,
              onPressed: onForgot,
            ),
          ),
        ],
      ),
    );
  }
}
