import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/di.dart';
import '../../domain/entities/ai_model_status.dart';
import '../view_models/ai_model_view_model.dart';
import 'ai_model_download_flow.dart';

const _shownKey = 'ai_prompt_shown';

/// 온보딩이 끝난 뒤 앱 틀이 처음 뜰 때 "AI 번역 모델을 받을 수 있어요" 안내 시트를 딱 한 번 띄운다 (NA-27).
/// 바로 받지 않는다: [나중에 하기] 또는 [받기 → 확인 창]. 어느 쪽이든 다시 띄우지 않고, 이 기기에서 AI를 못 쓰거나
/// 모델 주소가 없거나 이미 받았으면 띄우지 않는다.
class AiDownloadPromptHost extends ConsumerStatefulWidget {
  const AiDownloadPromptHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AiDownloadPromptHost> createState() =>
      _AiDownloadPromptHostState();
}

class _AiDownloadPromptHostState extends ConsumerState<AiDownloadPromptHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShow());
  }

  Future<void> _maybeShow() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if ((prefs.getInt(_shownKey) ?? 0) != 0) return;
      final settings = await ref.read(getSettingsProvider)();
      if (!settings.onboardingCompleted) return;
      final status = await ref.read(aiModelViewModelProvider.future);
      if (!status.supported || !status.configured || status.isInstalled) return;
      if (!mounted) return;
      // 보여 주기 전에 저장해, 시트가 떠 있는 중에 앱이 꺼져도 다시 뜨지 않게 한다.
      await prefs.setInt(_shownKey, 1);
      if (!mounted) return;
      final download = await _showSheet(context, status);
      if (download == true && mounted) {
        await confirmAndDownloadAiModel(context, ref);
      }
    } catch (e, st) {
      // 안내 시트는 없어도 되는 보조 기능이라 앱을 막지 않고 로그만 남긴다.
      debugPrint('AI 안내 시트 실패: $e\n$st');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

Future<bool?> _showSheet(BuildContext context, AiModelStatus status) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (sheetContext) => AppChoiceSheetBody(
      children: [
        AppSheetTitle(
          l10n.settingsAiPromptTitle,
          hint: l10n.settingsAiPromptBody(
            aiModelSizeLabel(AiModelStatus.approximateBytes),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  label: l10n.settingsAiPromptLater,
                  onPressed: () => Navigator.of(sheetContext).pop(false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: l10n.settingsAiPromptDownload,
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
