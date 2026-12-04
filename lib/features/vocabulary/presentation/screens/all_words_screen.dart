import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/all_words_view_model.dart';
import '../view_models/wordbooks_view_model.dart';
import '../widgets/fold_section.dart';
import '../widgets/word_line.dart';

enum _View { byBook, newest, alphabetical }

/// 전체 단어 (AD-05, 시안 "전체 단어"): 바에 개수 + 보기 알약.
/// "단어장별"은 접고 펼 수 있는 단어장 묶음, 나머지는 한 줄로 이어진 목록. 검색은 단어장 화면의 검색 칸에서.
class AllWordsScreen extends ConsumerStatefulWidget {
  const AllWordsScreen({super.key});

  @override
  ConsumerState<AllWordsScreen> createState() => _AllWordsScreenState();
}

class _AllWordsScreenState extends ConsumerState<AllWordsScreen> {
  _View _view = _View.byBook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(allWordsViewModelProvider).value;
    final model = ref.read(allWordsViewModelProvider.notifier);
    final books = ref.watch(wordbooksViewModelProvider).value ?? const [];
    final words = state?.words ?? const <VocabularyWord>[];
    final labels = {
      _View.byBook: l10n.vocabGroupByBook,
      _View.newest: l10n.vocabSortNewest,
      _View.alphabetical: l10n.vocabSortAlphabetical,
    };

    Widget line(VocabularyWord word) => WordLine(
      word: word,
      onTap: () async {
        await context.push(AppRoutes.wordPath(word.id));
        // 상세에서 고치거나 지웠을 수 있다.
        await model.refresh();
      },
    );

    List<Widget> groups() => [
      for (final b in books)
        if (words.any((w) => w.wordbookIds.contains(b.id)))
          FoldSection(
            key: ValueKey(b.id),
            title: b.name,
            count: words.where((w) => w.wordbookIds.contains(b.id)).length,
            children: [
              for (final w in words)
                if (w.wordbookIds.contains(b.id)) line(w),
            ],
          ),
    ];

    return AppPage(
      header: AppHeader(
        title: l10n.vocabAllWords,
        count: state == null ? null : words.length,
        trailing: AppPopupMenu<_View>(
          label: labels[_view]!,
          values: _View.values,
          selected: _view,
          itemLabel: (v) => labels[v]!,
          onSelected: (v) {
            setState(() => _view = v);
            model.setSort(
              v == _View.alphabetical ? WordSort.alphabetical : WordSort.newest,
            );
          },
        ),
      ),
      padding: EdgeInsets.zero,
      topPadding: 0,
      placeholder: state != null && words.isEmpty
          ? AppEmptyState(
              icon: Symbols.menu_book_rounded,
              title: l10n.vocabNoWords,
            )
          : null,
      children: [
        if (state == null)
          const SizedBox.shrink()
        else if (_view == _View.byBook)
          ...groups()
        else
          AppTileGroup(children: [for (final w in words) line(w)]),
      ],
    );
  }
}
