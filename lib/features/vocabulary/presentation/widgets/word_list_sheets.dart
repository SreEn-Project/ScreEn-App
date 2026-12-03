import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/word_view_mode.dart';

String wordSortLabel(AppLocalizations l10n, WordSort sort) => switch (sort) {
  WordSort.newest => l10n.vocabSortNewest,
  WordSort.oldest => l10n.vocabSortOldest,
  WordSort.alphabetical => l10n.vocabSortAlphabetical,
  WordSort.accuracyHigh => l10n.vocabSortAccuracyHigh,
  WordSort.accuracyLow => l10n.vocabSortAccuracyLow,
};

String wordViewLabel(AppLocalizations l10n, WordViewMode mode) =>
    switch (mode) {
      WordViewMode.both => l10n.vocabViewBoth,
      WordViewMode.wordOnly => l10n.vocabViewWordOnly,
      WordViewMode.meaningOnly => l10n.vocabViewMeaningOnly,
    };

/// 메뉴 · 설정 줄 오른쪽에 쓰는 짧은 이름 ("단어 + 뜻").
String wordViewShortLabel(AppLocalizations l10n, WordViewMode mode) =>
    mode == WordViewMode.both
    ? l10n.vocabViewBothShort
    : wordViewLabel(l10n, mode);

/// "단어 정렬" 시트 (시안). 고르면 모든 단어 목록에 적용하고 닫는다.
Future<void> showWordSortSheet(BuildContext context) =>
    _show(context, (context, ref) {
      final l10n = AppLocalizations.of(context);
      return [
        AppSheetTitle(l10n.vocabSortSheetTitle, hint: l10n.vocabSortSheetHint),
        AppSheetChoices<WordSort>(
          values: WordSort.values,
          selected: ref.watch(wordSortProvider),
          title: (v) => wordSortLabel(l10n, v),
          radio: true,
          onSelected: (v) {
            ref.read(wordSortProvider.notifier).set(v);
            Navigator.of(context).pop();
          },
        ),
      ];
    });

/// "보기 방식" 시트 (시안). 고르면 모든 단어 목록에 적용하고 닫는다.
Future<void> showWordViewSheet(BuildContext context) =>
    _show(context, (context, ref) {
      final l10n = AppLocalizations.of(context);
      return [
        AppSheetTitle(l10n.vocabMenuView, hint: l10n.vocabViewHint),
        AppSheetChoices<WordViewMode>(
          values: WordViewMode.values,
          selected: ref.watch(wordViewModeProvider),
          title: (v) => wordViewLabel(l10n, v),
          hint: (v) => switch (v) {
            WordViewMode.both => l10n.vocabViewBothHint,
            WordViewMode.wordOnly => l10n.vocabViewWordOnlyHint,
            WordViewMode.meaningOnly => l10n.vocabViewMeaningOnlyHint,
          },
          radio: true,
          onSelected: (v) {
            ref.read(wordViewModeProvider.notifier).set(v);
            Navigator.of(context).pop();
          },
        ),
      ];
    });

Future<void> _show(
  BuildContext context,
  List<Widget> Function(BuildContext, WidgetRef) children,
) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (_) => Consumer(
    builder: (context, ref, _) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppTokens.space16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children(context, ref),
        ),
      ),
    ),
  ),
);
