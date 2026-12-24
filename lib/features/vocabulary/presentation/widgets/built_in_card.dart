import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../language/domain/entities/supported_language.dart';
import '../../domain/entities/built_in_wordbook.dart';
import '../view_models/built_in_wordbooks_view_model.dart';
import '../view_models/wordbooks_view_model.dart';

/// 기본 제공 단어장의 이름 · 설명. 모르는 id면 id를 그대로 쓴다.
(String, String) builtInLabels(AppLocalizations l10n, String id) =>
    switch (id) {
      'en-daily' => (l10n.builtInDaily, l10n.builtInDailyHint),
      'en-spoken' => (l10n.builtInSpoken, l10n.builtInSpokenHint),
      'en-toeic' => (l10n.builtInToeic, l10n.builtInToeicHint),
      'en-business' => (l10n.builtInBusiness, l10n.builtInBusinessHint),
      'en-academic' => (l10n.builtInAcademic, l10n.builtInAcademicHint),
      'ja-daily' => (l10n.builtInJaDaily, l10n.builtInJaDailyHint),
      'ja-n5n4' => (l10n.builtInJaN5N4, l10n.builtInJaN5N4Hint),
      'ja-n3' => (l10n.builtInJaN3, l10n.builtInJaN3Hint),
      'ja-n2' => (l10n.builtInJaN2, l10n.builtInJaN2Hint),
      'ja-n1' => (l10n.builtInJaN1, l10n.builtInJaN1Hint),
      'zh-news' => (l10n.builtInZhNews, l10n.builtInZhNewsHint),
      'zh-business' => (l10n.builtInZhBusiness, l10n.builtInBusinessHint),
      // 나머지 언어는 "일상 <언어>" 한 권씩
      _ when id.endsWith('-daily') => (
        l10n.builtInDailyLanguage(
          SupportedLanguage.byCode(id.split('-').first)
              .displayName(l10n.localeName),
        ),
        l10n.builtInDailyHint,
      ),
      _ => (id, ''),
    };

/// 기본 제공 단어장 카드 (AD-24, 시안 "단어장" `.fc`): 232×150, 아래에 제목 19 · 설명.
/// 받기 전에는 단어 수 + "받기", 받은 뒤에는 검은 진행 막대 + "외움 n / m". 누르면 받거나 단어장을 연다.
class BuiltInCard extends ConsumerWidget {
  const BuiltInCard({super.key, required this.book});

  final BuiltInWordbook book;

  Future<void> _download(
    BuildContext context,
    WidgetRef ref,
    String name,
  ) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(builtInDownloadsProvider.notifier)
        .download(book.id, name);
    if (result == null || !context.mounted) return;
    switch (result) {
      case BuiltInDownloadResult.done:
        AppToast.show(context, l10n.builtInDone(name));
      case BuiltInDownloadResult.network:
        AppToast.show(
          context,
          l10n.builtInNoNetwork,
          kind: AppMessageKind.error,
        );
      case BuiltInDownloadResult.failed:
        AppToast.show(context, l10n.builtInFailed, kind: AppMessageKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sub = theme.textTheme.bodySmall?.copyWith(fontSize: AppType.caption);
    final (title, hint) = builtInLabels(l10n, book.id);
    final books = ref.watch(wordbooksViewModelProvider).value;
    final saved = books?.where((b) => b.builtInId == book.id).firstOrNull;
    final loading = ref.watch(
      builtInDownloadsProvider.select((ids) => ids.contains(book.id)),
    );

    return SizedBox(
      width: 232,
      child: AppCard.elevated(
        // 단어장 목록을 읽기 전에는 받았는지 알 수 없다.
        onTap: books == null || loading
            ? null
            : saved == null
            ? () => _download(context, ref, title)
            : () async {
                final model = ref.read(wordbooksViewModelProvider.notifier);
                await context.push(AppRoutes.wordbookPath(saved.id));
                await model.refresh();
              },
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: AppType.featureTitle,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: sub,
            ),
            const SizedBox(height: 10),
            if (saved == null)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.vocabWordCount(book.wordCount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: sub,
                    ),
                  ),
                  if (loading) ...[
                    const AppSpinner(size: 16, strokeWidth: 2),
                    const SizedBox(width: AppTokens.space8),
                    Text(l10n.builtInDownloading, style: sub),
                  ] else if (books != null)
                    AppPillButton(label: l10n.builtInDownload),
                ],
              )
            else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  height: 4,
                  child: ColoredBox(
                    color: colors.surfaceContainerHigh,
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: saved.wordCount == 0
                          ? 0
                          : (saved.memorizedCount / saved.wordCount).clamp(
                              0,
                              1,
                            ),
                      child: ColoredBox(color: colors.onSurface),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.vocabBuiltInMemorized(
                  saved.memorizedCount,
                  saved.wordCount,
                ),
                style: sub,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
