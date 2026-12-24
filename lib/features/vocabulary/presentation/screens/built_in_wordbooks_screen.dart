import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/built_in_wordbooks_view_model.dart';
import '../widgets/built_in_card.dart';

/// 기본 제공 단어장 전체 보기 (AD-24).
class BuiltInWordbooksScreen extends ConsumerWidget {
  const BuiltInWordbooksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final builtIn = ref.watch(builtInWordbooksProvider).value;
    return AppPage(
      title: l10n.vocabBuiltIn,
      placeholder: builtIn != null && builtIn.isEmpty
          ? AppEmptyState(
              icon: Symbols.library_books_rounded,
              title: l10n.vocabBuiltInEmpty,
              message: l10n.vocabBuiltInEmptyHint,
            )
          : null,
      children: [
        for (final book in builtIn ?? const [])
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.space12),
            child: SizedBox(height: 150, child: BuiltInCard(book: book)),
          ),
      ],
    );
  }
}
