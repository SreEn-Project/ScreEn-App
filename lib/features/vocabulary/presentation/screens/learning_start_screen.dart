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
import '../widgets/vocabulary_sheets.dart';
import '../widgets/wordbook_selector.dart';

/// 학습 시작 (L-01, AD-07, 새 시안): 학습할 단어장을 고르고, 학습 방식 타일을 골라 아래 버튼으로 시작한다.
/// 암기 테스트(AD-09) · 카드 학습(AD-08)이 열려 있고 선 잇기(AD-11) · 하강형 타이핑(AD-12) · 단어 조립(AD-13)이 열려 있다.
class LearningStartScreen extends ConsumerStatefulWidget {
  const LearningStartScreen({super.key, this.initialWordbookId});

  /// 미리 골라 둘 단어장 (단어장 상세에서 들어올 때).
  final int? initialWordbookId;

  @override
  ConsumerState<LearningStartScreen> createState() =>
      _LearningStartScreenState();
}

class _LearningStartScreenState extends ConsumerState<LearningStartScreen> {
  Set<int> _selectedIds = {};

  /// 고른 학습 방식 (새 시안: 타일을 골라 두고 아래 버튼으로 시작).
  int _mode = 0;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialWordbookId;
    if (initial != null) _selectedIds = {initial};
  }

  /// 고른 단어장 중 실제로 있는 것. 하나도 없으면 첫 단어장.
  WordbookSelection _selection(List<Wordbook> books) {
    final ids = {
      for (final b in books)
        if (_selectedIds.contains(b.id)) b.id,
    };
    if (ids.isEmpty && books.isNotEmpty) ids.add(books.first.id);
    return WordbookSelection(ids);
  }

  Future<void> _pick(List<Wordbook> books, WordbookSelection selection) async {
    final picked = await showWordbookMultiPickerSheet(
      context,
      books: books,
      selectedIds: selection.ids.toSet(),
      title: AppLocalizations.of(context).learnPickBook,
    );
    if (picked != null && mounted) {
      setState(() => _selectedIds = picked.toSet());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final books = ref.watch(wordbooksViewModelProvider).value;
    final selection = books == null ? null : _selection(books);
    final selected = books == null ? null : selection!.summarize(books);
    final modes = [
      _Mode(
        icon: Symbols.style_rounded,
        pastel: AppPastel.mint,
        title: l10n.learnCards,
        hint: l10n.learnCardsHint,
        path: AppRoutes.flashcardsPath,
      ),
      _Mode(
        icon: Symbols.checklist_rounded,
        pastel: AppPastel.peach,
        title: l10n.learnTest,
        hint: l10n.learnTestHint,
        path: AppRoutes.wordTestPath,
      ),
      _Mode(
        icon: Symbols.link_rounded,
        pastel: AppPastel.sky,
        title: l10n.learnMatch,
        hint: l10n.learnMatchHint,
        path: AppRoutes.lineMatchPath,
      ),
      _Mode(
        icon: Symbols.arrow_downward_rounded,
        pastel: AppPastel.lilac,
        title: l10n.learnFall,
        hint: l10n.learnFallHint,
        path: AppRoutes.fallingPath,
      ),
      _Mode(
        icon: Symbols.extension_rounded,
        pastel: AppPastel.butter,
        title: l10n.learnAssemble,
        hint: l10n.learnAssembleHint,
        path: AppRoutes.assemblyPath,
      ),
    ];

    Widget body;
    if (books == null) {
      body = const SizedBox.shrink();
    } else if (books.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.only(top: AppTokens.sectionGap),
        child: Column(
          children: [
            const IconBadge(icon: Symbols.menu_book_rounded, size: 48),
            const SizedBox(height: AppTokens.space12),
            Text(l10n.learnNoBooks, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppTokens.space4),
            Text(
              l10n.learnNoBooksHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      );
    } else {
      final count = selected?.wordCount ?? 0;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(l10n.learnBook),
          const SizedBox(height: AppTokens.sectionTitleGap),
          WordbookSelector(
            label: selected?.name ?? '',
            count: selected?.wordCount,
            onTap: () => _pick(books, selection!),
          ),
          if (selected != null) ...[
            const SizedBox(height: AppTokens.space12),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.sectionTitleIndent,
              ),
              child: Text(
                l10n.learnBookStats(
                  selected.wordCount,
                  selected.memorizedCount,
                ),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
          const SizedBox(height: AppTokens.sectionGap),
          SectionTitle(l10n.learnTypes),
          const SizedBox(height: AppTokens.sectionTitleGap),
          _ModeGrid(
            modes: modes,
            selected: _mode,
            enabled: count > 0,
            onSelect: (i) => setState(() => _mode = i),
          ),
          if (count == 0) ...[
            const SizedBox(height: AppTokens.space12),
            Text(l10n.learnTestNeedWords, style: theme.textTheme.bodySmall),
          ],
        ],
      );
    }

    final ready = books != null && selected != null && (selected.wordCount) > 0;
    return AppPage(
      title: l10n.learnTitle,
      bottom: books == null || books.isEmpty
          ? null
          : AppButton(
              label: l10n.learnStartWith(modes[_mode].title),
              onPressed: ready
                  ? () => context.push(modes[_mode].path(selection!.ids))
                  : null,
            ),
      children: [body],
    );
  }
}

class _Mode {
  const _Mode({
    required this.icon,
    required this.pastel,
    required this.title,
    required this.hint,
    required this.path,
  });

  final IconData icon;
  final AppPastel pastel;
  final String title;
  final String hint;
  final String Function(List<int> ids) path;
}

/// 학습 방식 2열 파스텔 타일 (새 시안 "학습 시작"): 이름 · 짧은 설명 + 오른쪽 아래 흐린 큰 아이콘.
/// 고른 타일은 초록 2dp 테두리 + 오른쪽 위 체크.
class _ModeGrid extends StatelessWidget {
  const _ModeGrid({
    required this.modes,
    required this.selected,
    required this.enabled,
    required this.onSelect,
  });

  final List<_Mode> modes;
  final int selected;
  final bool enabled;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - AppTokens.space12) / 2;
        return Wrap(
          spacing: AppTokens.space12,
          runSpacing: AppTokens.space12,
          children: [
            for (final (i, mode) in modes.indexed)
              SizedBox(
                width: width,
                height: 88,
                child: Opacity(
                  opacity: enabled ? 1 : 0.45,
                  child: AppPastelCard(
                    pastel: mode.pastel,
                    selected: enabled && i == selected,
                    onTap: enabled ? () => onSelect(i) : null,
                    padding: EdgeInsets.zero,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppTokens.radiusCard - 2,
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -12,
                            bottom: -12,
                            child: Transform.rotate(
                              angle: -0.17,
                              child: Icon(
                                mode.icon,
                                size: 72,
                                color: tokens
                                    .pastel(mode.pastel)
                                    .text
                                    .withValues(alpha: 0.18),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mode.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  mode.hint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (enabled && i == selected)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: tokens.accentFill,
                                ),
                                child: Icon(
                                  Symbols.check_rounded,
                                  size: 14,
                                  weight: 700,
                                  color: theme.colorScheme.onTertiary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
