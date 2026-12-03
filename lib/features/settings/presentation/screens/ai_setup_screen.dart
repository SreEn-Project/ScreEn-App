import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/l10n/labels.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/translator_settings.dart';
import '../view_models/ai_options_view_model.dart';
import '../view_models/api_key_pin_view_model.dart';
import '../view_models/api_key_view_model.dart';
import '../widgets/api_key_sheet.dart';
import '../widgets/pin_sheets.dart';

/// 외부 AI 키 (S-06, 시안 "외부 AI 키"): 만 18세 확인(FL-09) · 본인 Gemini · Groq API 키(NA-13).
/// 연령 확인 전에는 키를 넣을 수 없고, 키 접근 PIN을 켜 두었으면 PIN을 넣어야 열린다.
/// 말투 · 용어집 · PIN은 "고급 설정"에 있다.
class AiSetupScreen extends ConsumerWidget {
  const AiSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ageConfirmed =
        ref.watch(aiOptionsViewModelProvider).value?.ageConfirmed ?? false;
    // 화면에 있는 동안은 PIN을 한 번만 묻도록 잠금 상태를 붙잡아 둔다.
    ref.watch(apiKeyPinViewModelProvider);

    Widget keyRow(EngineType engine) {
      final saved = ref.watch(apiKeyViewModelProvider(engine)).value;
      return AppSettingRow(
        title: l10n.apiKeyRow,
        value: saved == null ? l10n.apiKeyNone : l10n.apiKeySet,
        onTap: () => _openKey(context, ref, engine, ageConfirmed),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: AppHeaderColumn(
          children: [
            AppHeader(title: l10n.apiKeyTitle),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  AppRowSection(
                    title: l10n.aiAgeBand,
                    children: [
                      AppSettingRow(
                        title: l10n.aiAgeRow,
                        subtitle: l10n.aiAgeRowSub,
                        trailing: AppSwitch(
                          value: ageConfirmed,
                          onChanged: (value) => ref
                              .read(aiOptionsViewModelProvider.notifier)
                              .setAgeConfirmed(value),
                        ),
                      ),
                    ],
                  ),
                  for (final engine in aiKeyEngines)
                    AppRowSection(
                      title: l10n.engineBrand(engine),
                      children: [keyRow(engine)],
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.pagePadding,
                      AppTokens.space16,
                      AppTokens.pagePadding,
                      AppTokens.space16,
                    ),
                    child: Text(
                      l10n.apiKeyFootnote,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: AppType.caption,
                      ),
                    ),
                  ),
                  AppRowSection(
                    title: l10n.aiAdvancedBand,
                    children: [
                      AppSettingRow(
                        title: l10n.aiAdvancedRow,
                        subtitle: l10n.aiAdvancedRowSub,
                        onTap: () => context.push(AppRoutes.aiAdvanced),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openKey(
    BuildContext context,
    WidgetRef ref,
    EngineType engine,
    bool ageConfirmed,
  ) async {
    final l10n = AppLocalizations.of(context);
    if (!ageConfirmed) {
      AppToast.show(context, l10n.aiAgeNeeded);
      return;
    }
    final pin = await ref.read(apiKeyPinViewModelProvider.future);
    if (!context.mounted) return;
    if (pin.enabled && !pin.unlocked) {
      final entered = await showPinUnlockSheet(context, ref);
      if (entered == null || !context.mounted) return;
    }
    await showApiKeySheet(context, engine);
  }
}
