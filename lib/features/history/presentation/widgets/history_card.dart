import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../language/domain/entities/supported_language.dart';
import '../../domain/entities/history_entry.dart';
import 'history_detail_sheet.dart';

// 목록에서 보이는 최대 줄 수. 넘치는 글은 상세 시트에서 본다.
const _translatedMaxLines = 3;
const _originalMaxLines = 1;

/// 번역 기록 한 줄 (FL-13, 시안 `.hr`): 원문(작게) · 번역(굵게), 오른쪽에 시각 · 언어 방향.
/// 긴 글은 줄여 보이고, 누르면 상세 시트로 전체를 본다.
class HistoryCard extends StatelessWidget {
  const HistoryCard({super.key, required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final side = theme.textTheme.labelSmall?.copyWith(
      fontSize: AppType.micro,
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Pressable(
      onTap: () => HistoryDetailSheet.show(context, entry),
      scale: 0.99,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.pagePadding,
          vertical: 13,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.original,
                    maxLines: _originalMaxLines,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: AppType.body,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    entry.translated,
                    maxLines: _translatedMaxLines,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: AppType.title,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateFormat.jm(locale.toString()).format(entry.translatedAt),
                  style: side,
                ),
                const SizedBox(height: 3),
                Text(
                  '${historyLanguageName(entry.sourceLanguage, locale.languageCode)} → '
                  '${historyLanguageName(entry.targetLanguage, locale.languageCode)}',
                  style: side,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 언어 코드의 화면 표시 이름. 모르는 코드는 코드 그대로.
String historyLanguageName(String code, String uiLanguageCode) {
  for (final language in SupportedLanguage.all) {
    if (language.code == code) return language.displayName(uiLanguageCode);
  }
  return code;
}
