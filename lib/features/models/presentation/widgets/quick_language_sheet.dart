import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../language/domain/entities/supported_language.dart';

/// 빠른 언어 추가 시트 (시안 "빠른 언어 추가"): 받은 언어 가운데 여러 개를 골라 넣는다.
/// [room]개까지 고를 수 있다. 취소하면 null.
Future<List<String>?> showQuickLanguageSheet(
  BuildContext context, {
  required List<SupportedLanguage> candidates,
  required int room,
}) => showModalBottomSheet<List<String>>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (_) => _QuickLanguageSheet(candidates: candidates, room: room),
);

class _QuickLanguageSheet extends StatefulWidget {
  const _QuickLanguageSheet({required this.candidates, required this.room});

  final List<SupportedLanguage> candidates;
  final int room;

  @override
  State<_QuickLanguageSheet> createState() => _QuickLanguageSheetState();
}

class _QuickLanguageSheetState extends State<_QuickLanguageSheet> {
  final _picked = <String>[];

  void _toggle(String code) => setState(() {
    if (!_picked.remove(code) && _picked.length < widget.room) {
      _picked.add(code);
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.pagePadding,
              AppTokens.space8,
              AppTokens.pagePadding,
              AppTokens.space12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.quickAddTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: AppType.appBar,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppTokens.space12),
                Text(
                  widget.candidates.isEmpty
                      ? l10n.quickAddEmpty
                      : l10n.quickAddHint,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
          if (widget.candidates.isNotEmpty)
            Flexible(
              child: SingleChildScrollView(
                child: AppTileGroup(
                  children: [
                    for (final language in widget.candidates)
                      ColoredBox(
                        color: _picked.contains(language.code)
                            ? colors.primaryContainer
                            : Colors.transparent,
                        child: AppSettingRow(
                          title: language.nativeName,
                          trailing: const SizedBox.shrink(),
                          onTap: () => _toggle(language.code),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppTokens.pagePadding),
            child: Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    label: l10n.modelsCancel,
                    quietBorder: true,
                    height: 50,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: l10n.quickAddConfirm(_picked.length),
                    height: 50,
                    onPressed: _picked.isEmpty
                        ? null
                        : () => Navigator.of(context).pop(_picked),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
