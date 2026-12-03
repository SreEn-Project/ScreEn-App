import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/wordbooks_view_model.dart';
import '../widgets/wordbook_card.dart';

enum _Order { recent, name, count }

/// 내 단어장 전체 보기 (시안 "내 단어장"): 바에 개수 + 정렬 알약, 아래에 단어장 줄.
class MyWordbooksScreen extends ConsumerStatefulWidget {
  const MyWordbooksScreen({super.key});

  @override
  ConsumerState<MyWordbooksScreen> createState() => _MyWordbooksScreenState();
}

class _MyWordbooksScreenState extends ConsumerState<MyWordbooksScreen> {
  _Order _order = _Order.recent;

  List<Wordbook> _sorted(List<Wordbook> books) {
    DateTime recency(Wordbook b) => b.lastStudiedAt ?? b.createdAt;
    return books.toList()..sort(
      (a, b) => switch (_order) {
        _Order.recent => recency(b).compareTo(recency(a)),
        _Order.name => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        _Order.count => b.wordCount.compareTo(a.wordCount),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(wordbooksViewModelProvider.notifier);
    final books = ref.watch(wordbooksViewModelProvider).value;
    final samples = ref.watch(wordbookSamplesProvider).value ?? const {};
    final labels = {
      _Order.recent: l10n.vocabMineRecent,
      _Order.name: l10n.vocabMineName,
      _Order.count: l10n.vocabMineCount,
    };
    // 색은 단어장 목록에서의 순서를 따라야 두 화면이 같다.
    final order = {
      if (books != null)
        for (final (i, b) in books.indexed) b.id: i,
    };

    return AppPage(
      header: AppHeader(
        title: l10n.vocabMyBooks,
        count: books?.length,
        trailing: AppPopupMenu<_Order>(
          label: labels[_order]!,
          values: _Order.values,
          selected: _order,
          itemLabel: (v) => labels[v]!,
          onSelected: (v) => setState(() => _order = v),
        ),
      ),
      padding: EdgeInsets.zero,
      topPadding: AppTokens.space12,
      children: [
        if (books == null)
          const SizedBox.shrink()
        else if (books.isEmpty)
          AppEmptyState(
            icon: Symbols.menu_book_rounded,
            title: l10n.vocabEmpty,
            message: l10n.vocabEmptyHint,
          )
        else
          AppTileGroup(
            children: [
              for (final book in _sorted(books))
                WordbookCard(
                  book: book,
                  pastel: wordbookPastel(book, order[book.id]!),
                  samples: samples[book.id] ?? const [],
                  onTap: () async {
                    await context.push(AppRoutes.wordbookPath(book.id));
                    await model.refresh();
                  },
                ),
            ],
          ),
      ],
    );
  }
}
