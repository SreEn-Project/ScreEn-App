import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../language/domain/entities/supported_language.dart';
import '../view_models/built_in_wordbooks_view_model.dart';
import '../widgets/built_in_card.dart';

/// 기본 제공 단어장 전체 보기 (AD-24). 언어별로 묶는다.
class BuiltInWordbooksScreen extends ConsumerWidget {
  const BuiltInWordbooksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final builtIn = ref.watch(builtInWordbooksProvider).value;
    final locale = Localizations.localeOf(context).languageCode;
    final languages = {for (final b in builtIn ?? const []) b.language};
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
        for (final (i, language) in languages.indexed) ...[
          if (i > 0) const SizedBox(height: AppTokens.space12),
          SectionLabel(SupportedLanguage.byCode(language).displayName(locale)),
          const SizedBox(height: AppTokens.space8),
          for (final book in builtIn!.where((b) => b.language == language))
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.space12),
              child: SizedBox(height: 150, child: BuiltInCard(book: book)),
            ),
        ],
      ],
    );
  }
}
