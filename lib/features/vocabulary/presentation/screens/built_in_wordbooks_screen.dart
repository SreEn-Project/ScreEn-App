import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/built_in_card.dart';

/// 기본 제공 단어장 전체 보기. 아직 담긴 단어장이 없다 (UI 전용).
class BuiltInWordbooksScreen extends StatelessWidget {
  const BuiltInWordbooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.vocabBuiltIn,
      placeholder: builtInWordbooks.isEmpty
          ? AppEmptyState(
              icon: Symbols.library_books_rounded,
              title: l10n.vocabBuiltInEmpty,
              message: l10n.vocabBuiltInEmptyHint,
            )
          : null,
      children: [
        for (final book in builtInWordbooks)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.space12),
            child: SizedBox(height: 150, child: BuiltInCard(book: book)),
          ),
      ],
    );
  }
}
