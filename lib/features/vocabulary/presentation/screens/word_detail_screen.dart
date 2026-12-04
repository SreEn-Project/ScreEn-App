import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/word_detail_view_model.dart';
import '../view_models/word_edit_view_model.dart';
import '../view_models/wordbooks_view_model.dart';
import '../widgets/vocabulary_sheets.dart';

/// 단어 상세 (X-05, AD-06, 시안 "단어 상세"): 단어 · 발음 · 품사 / 뜻(번호 · 예문 · 출처)
/// / 들어 있는 단어장마다의 진도 / "단어 수정". ⋮ 에서 단어 삭제.
class WordDetailScreen extends ConsumerWidget {
  const WordDetailScreen({super.key, required this.wordId});

  final int wordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(wordDetailViewModelProvider(wordId));
    final word = state.value;

    return Scaffold(
      body: SafeArea(
        child: AppHeaderColumn(
          children: [
            AppHeader(
              title: word?.word ?? l10n.vocabWordDetailTitle,
              trailing: word == null
                  ? null
                  : Builder(
                      builder: (anchor) => AppIconButton(
                        icon: LucideIcons.ellipsisVertical,
                        tooltip: l10n.vocabMenu,
                        plain: true,
                        size: 44,
                        onPressed: () => _showMenu(context, anchor, ref, word),
                      ),
                    ),
            ),
            Expanded(
              child: switch (state) {
                AsyncData(:final value) when value != null => _Content(value),
                AsyncData() => Padding(
                  padding: const EdgeInsets.only(top: AppTokens.sectionGap),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Text(
                      l10n.vocabWordGone,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ),
                _ => const SizedBox.expand(),
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showMenu(
    BuildContext context,
    BuildContext anchor,
    WidgetRef ref,
    VocabularyWord word,
  ) async {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(wordDetailViewModelProvider(wordId).notifier);
    final delete = await showAppMenu<bool>(
      context,
      anchor: anchor,
      items: [
        AppMenuItem(
          value: true,
          label: l10n.vocabDeleteWord,
          destructive: true,
        ),
      ],
    );
    if (delete != true || !context.mounted) return;
    final confirmed = await showDeleteConfirmSheet(
      context,
      title: l10n.vocabDeleteWordTitle,
      body: word.word,
    );
    if (!confirmed) return;
    await model.delete();
    if (context.mounted) context.pop();
  }
}

class _Content extends ConsumerWidget {
  const _Content(this.word);

  final VocabularyWord word;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final progress = ref.watch(wordProgressProvider(word.id)).value ?? const [];
    final books = ref.watch(wordbooksViewModelProvider).value ?? const [];
    final meanings = meaningsOf(word);
    final sub = [?word.pronunciation, ?word.partOfSpeech].join(' · ');

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.pagePadding,
            vertical: 18,
          ),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.outlineVariant)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                word.word,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: AppType.headline,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (sub.isNotEmpty) ...[
                const SizedBox(height: AppTokens.space4),
                Text(
                  sub,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: AppType.bodyL,
                    color: bodyInkColor(colors),
                  ),
                ),
              ],
            ],
          ),
        ),
        AppSectionBand(l10n.vocabMeaningsBand(meanings.length)),
        AppTileGroup(
          children: [
            for (var i = 0; i < meanings.length; i++)
              _MeaningRow(number: i + 1, meaning: meanings[i]),
          ],
        ),
        if (progress.isNotEmpty) ...[
          AppSectionBand(l10n.vocabTitle),
          AppTileGroup(
            children: [
              for (final p in progress)
                AppSettingRow(
                  title:
                      books
                          .where((b) => b.id == p.wordbookId)
                          .firstOrNull
                          ?.name ??
                      '',
                  subtitle: _progressLabel(l10n, p),
                  onTap: () =>
                      context.push(AppRoutes.wordbookPath(p.wordbookId)),
                ),
            ],
          ),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.formInset,
            AppTokens.space12,
            AppTokens.formInset,
            AppTokens.sectionGap,
          ),
          child: AppButton(
            label: l10n.vocabEditWord,
            height: 52,
            leading: const Icon(LucideIcons.pencil, size: 18),
            onPressed: () async {
              await context.push(AppRoutes.wordEditPath(word.id));
              if (!context.mounted) return;
              ref.invalidate(wordProgressProvider(word.id));
              await ref
                  .read(wordDetailViewModelProvider(word.id).notifier)
                  .reload();
            },
          ),
        ),
      ],
    );
  }

  String _progressLabel(AppLocalizations l10n, WordbookProgress p) {
    final status = p.memorized
        ? l10n.vocabMemorizedShort
        : l10n.vocabStudyingShort;
    return p.attemptCount == 0
        ? l10n.vocabProgressUnsolved(status)
        : l10n.vocabProgressSolved(status, p.attemptCount, p.correctCount);
  }
}

/// 뜻 한 줄 (시안): 번호 동그라미 + 뜻 15 · 예문 13 · 출처 알약 11.
class _MeaningRow extends StatelessWidget {
  const _MeaningRow({required this.number, required this.meaning});

  final int number;
  final WordMeaning meaning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.pagePadding,
        vertical: AppTokens.rowPaddingV,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primaryContainer,
            ),
            child: Text(
              '$number',
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: AppType.caption,
                fontWeight: FontWeight.w800,
                color: colors.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(meaning.meaning, style: rowTitleStyle(theme)),
                if (meaning.sentence != null) ...[
                  const SizedBox(height: 6),
                  SelectableText(
                    meaning.sentence!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: AppType.body,
                      color: bodyInkColor(colors),
                      height: 1.5,
                    ),
                  ),
                ],
                if (meaning.sourceApp != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppTokens.radiusXs),
                    ),
                    child: Text(
                      l10n.vocabSourceFrom(meaning.sourceApp!),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: AppType.micro,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
