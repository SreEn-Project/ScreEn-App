import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/l10n/labels.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/translator_settings.dart';
import '../view_models/api_key_view_model.dart';

/// 엔진별 키 발급 페이지.
final _keyUrls = {
  EngineType.gemini: Uri.parse('https://aistudio.google.com/apikey'),
  EngineType.groq: Uri.parse('https://console.groq.com/keys'),
};

/// 키 입력 시트 (NA-13, 시안 "외부 AI 키 입력"): 키 칸 · 안내(누르면 발급 페이지) · 저장 · 키 삭제.
/// 저장하면 바로 연결을 확인해 알려 준다.
Future<void> showApiKeySheet(BuildContext context, EngineType engine) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ApiKeySheet(engine),
    );

class _ApiKeySheet extends ConsumerStatefulWidget {
  const _ApiKeySheet(this.engine);

  final EngineType engine;

  @override
  ConsumerState<_ApiKeySheet> createState() => _ApiKeySheetState();
}

class _ApiKeySheetState extends ConsumerState<_ApiKeySheet> {
  final _controller = TextEditingController();
  bool _filled = false;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(apiKeyViewModelProvider(widget.engine).notifier);
    final key = _controller.text.trim();
    setState(() => _busy = true);
    await model.save(key);
    final reason = await model.test(key);
    if (!mounted) return;
    AppToast.show(
      context,
      reason == null
          ? l10n.apiKeySavedTested
          : l10n.apiKeySavedUntested(reason),
    );
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final brand = l10n.engineBrand(widget.engine);
    final ok = await showAppConfirm(
      context,
      title: l10n.apiKeyDeleteTitle(brand),
      message: l10n.apiKeyDeleteBody(brand),
      confirmLabel: l10n.vocabDelete,
      cancelLabel: l10n.vocabCancel,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await ref.read(apiKeyViewModelProvider(widget.engine).notifier).clear();
    if (!mounted) return;
    AppToast.show(context, l10n.apiKeyRemovedToast);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final async = ref.watch(apiKeyViewModelProvider(widget.engine));
    final saved = async.isLoading ? null : async.value;
    if (!_filled && saved != null) {
      _controller.text = saved;
      _filled = true;
    }
    final text = _controller.text.trim();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppTokens.pagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSheetTitle(
                l10n.apiKeySheetTitle(l10n.engineBrand(widget.engine)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.pagePadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: _controller,
                      hint: l10n.apiKeyHintFor(widget.engine),
                      obscure: true,
                      highlighted: true,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    Pressable(
                      onTap: () => launchUrl(
                        _keyUrls[widget.engine]!,
                        mode: LaunchMode.externalApplication,
                      ),
                      scale: 1,
                      child: Text(
                        widget.engine == EngineType.groq
                            ? l10n.apiKeySheetHintGroq
                            : l10n.apiKeySheetHintGemini,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: AppType.caption,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space12),
                    AppButton(
                      label: l10n.vocabSave,
                      height: 52,
                      onPressed: text.isEmpty || _busy ? null : _save,
                    ),
                    if (saved != null) ...[
                      const SizedBox(height: AppTokens.pagePadding),
                      Container(height: 1, color: colors.outline),
                      const SizedBox(height: AppTokens.space16),
                      AppButton.dangerOutline(
                        label: l10n.apiKeyDelete,
                        height: 46,
                        onPressed: _delete,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
