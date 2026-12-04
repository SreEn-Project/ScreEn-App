import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../view_models/wordbooks_view_model.dart';
import '../widgets/wordbook_card.dart';

enum _Order { recent, name, count }

/// [showWordbookPickScreen]에서 "새 단어장"을 골랐을 때 돌려주는 값.
const pickNewWordbook = -1;

/// 내 단어장 목록에서 단어장 하나 고르기 (AD-03, AD-06). 고르면 그 id를, [allowCreate]에서
/// "새 단어장"을 고르면 [pickNewWordbook]을, 뒤로 가면 null을 돌려준다.
/// [excludedIds]는 목록에서 빼고 [selectedId] 줄에는 체크를 한다.
Future<int?> showWordbookPickScreen(
  BuildContext context, {
  required String title,
  Set<int> excludedIds = const {},
  int? selectedId,
  bool allowCreate = false,
}) {
  FocusScope.of(context).unfocus();
  return Navigator.of(context, rootNavigator: true).push<int>(
    MaterialPageRoute(
      builder: (_) => MyWordbooksScreen(
        pick: WordbookPick(
          title: title,
          excludedIds: excludedIds,
          selectedId: selectedId,
          allowCreate: allowCreate,
        ),
      ),
    ),
  );
}

/// [MyWordbooksScreen]을 고르기 목록으로 쓸 때의 설정.
class WordbookPick {
  const WordbookPick({
    required this.title,
    this.excludedIds = const {},
    this.selectedId,
    this.allowCreate = false,
  });

  final String title;
  final Set<int> excludedIds;
  final int? selectedId;
  final bool allowCreate;
}

/// 내 단어장 전체 보기 (시안 "내 단어장"): 바에 개수 + 정렬 알약, 아래에 단어장 줄.
/// [pick]이 있으면 같은 목록에서 단어장 하나를 고른다.
class MyWordbooksScreen extends ConsumerStatefulWidget {
  const MyWordbooksScreen({super.key, this.pick});

  final WordbookPick? pick;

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

    final pick = widget.pick;
    final shown = books == null
        ? null
        : [
            for (final b in books)
              if (!(pick?.excludedIds.contains(b.id) ?? false)) b,
          ];
    final canCreate = pick?.allowCreate ?? false;
    // 고르는 중에 남은 단어장이 없는 것과 단어장이 하나도 없는 것은 안내가 다르다.
    final allExcluded = pick != null && (books?.isNotEmpty ?? false);

    return AppPage(
      header: AppHeader(
        title: pick?.title ?? l10n.vocabMyBooks,
        count: shown?.length,
        leading: pick == null
            ? null
            : AppIconButton(
                icon: LucideIcons.chevronLeft,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                plain: true,
                size: 44,
                onPressed: () => Navigator.of(context).pop(),
              ),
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
      placeholder: shown != null && shown.isEmpty && !canCreate
          ? AppEmptyState(
              icon: Symbols.menu_book_rounded,
              title: allExcluded ? l10n.vocabMoveNoOther : l10n.vocabEmpty,
              message: allExcluded ? null : l10n.vocabEmptyHint,
            )
          : null,
      children: [
        if (shown == null)
          const SizedBox.shrink()
        else
          AppTileGroup(
            children: [
              for (final book in _sorted(shown))
                WordbookCard(
                  book: book,
                  pastel: wordbookPastel(book, order[book.id]!),
                  samples: samples[book.id] ?? const [],
                  selected: pick?.selectedId == null
                      ? null
                      : pick!.selectedId == book.id,
                  onTap: () async {
                    if (pick != null) {
                      Navigator.of(context).pop(book.id);
                      return;
                    }
                    await context.push(AppRoutes.wordbookPath(book.id));
                    await model.refresh();
                  },
                ),
              if (canCreate)
                AppSettingRow(
                  title: l10n.vocabNewBook,
                  trailing: Icon(
                    pick!.selectedId == pickNewWordbook
                        ? LucideIcons.check
                        : LucideIcons.plus,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  onTap: () => Navigator.of(context).pop(pickNewWordbook),
                ),
            ],
          ),
      ],
    );
  }
}
