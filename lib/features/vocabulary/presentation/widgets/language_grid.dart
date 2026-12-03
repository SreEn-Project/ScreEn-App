import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../language/domain/entities/supported_language.dart';

/// 많이 쓰는 순서 (시안 "언어 · 인기순").
const _popular = [
  'ko', 'en', 'ja', 'zh', 'es', 'fr', 'de', 'ru', 'pt', 'it', 'vi', 'th', //
  'ar', 'hi', 'tr', 'id', 'nl', 'pl', 'uk', 'sv', 'el', 'cs', 'hu', 'ro',
  'he', 'fa', 'ms', 'da', 'fi', 'no', 'bg', 'bn', 'tl', 'ur', 'ta', 'te',
  'mr', 'gu', 'kn', 'hr', 'sk', 'sl', 'lt', 'lv', 'et', 'ca', 'gl', 'ga',
  'cy', 'is', 'mk', 'sq', 'be', 'ka', 'af', 'sw', 'mt', 'ht', 'eo',
];

/// 검색의 언어 칸 (시안 `.lgrid`): 4열 × 4줄씩 옆으로 넘기고 아래에 쪽 점.
/// 첫 칸은 "전체". 저장한 단어가 있는 언어는 개수를 붙이고, 없는 언어는 흐리게 두고 못 누른다.
class LanguageGrid extends StatefulWidget {
  const LanguageGrid({
    super.key,
    required this.counts,
    required this.selected,
    required this.onSelected,
  });

  static int get languageCount => _popular.length;

  final Map<String, int> counts;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  State<LanguageGrid> createState() => _LanguageGridState();
}

class _LanguageGridState extends State<LanguageGrid> {
  int _page = 0;

  static const _perPage = 16;
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final cell = 36.0 * (scale > 1 ? scale : 1);
    final codes = <String?>[null, ..._popular];
    final pages = (codes.length / _perPage).ceil();

    Widget chip(String? code) {
      final count = code == null ? 0 : widget.counts[code] ?? 0;
      return _Chip(
        label: code == null
            ? l10n.searchAll
            : SupportedLanguage.byCode(code).displayName(locale),
        count: count,
        selected: widget.selected == code,
        onTap: code == null || count > 0 ? () => widget.onSelected(code) : null,
      );
    }

    Widget gridRow(List<String?> items, int r) => SizedBox(
      height: cell,
      child: Row(
        children: [
          for (var c = 0; c < 4; c++) ...[
            if (c > 0) const SizedBox(width: _gap),
            Expanded(
              child: r * 4 + c < items.length
                  ? chip(items[r * 4 + c])
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );

    return Column(
      children: [
        SizedBox(
          height: cell * 4 + _gap * 3,
          child: PageView.builder(
            itemCount: pages,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (context, page) {
              final items = codes.skip(page * _perPage).take(_perPage).toList();
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.pagePadding,
                ),
                child: Column(
                  children: [
                    for (var r = 0; r < 4; r++) ...[
                      if (r > 0) const SizedBox(height: _gap),
                      gridRow(items, r),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < pages; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _page
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final enabled = onTap != null;
    final color = selected
        ? colors.onPrimary
        : enabled
        ? colors.onSurface
        : colors.onSurfaceVariant.withValues(alpha: 0.8);
    return Pressable(
      onTap: onTap,
      scale: 0.97,
      semanticLabel: label,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space4),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surface,
          border: Border.all(color: selected ? colors.primary : colors.outline),
          borderRadius: BorderRadius.circular(AppTokens.radiusChip),
        ),
        child: Text.rich(
          TextSpan(
            text: label,
            children: [
              if (count > 0)
                TextSpan(
                  text: ' $count',
                  style: TextStyle(
                    fontSize: AppType.tiny,
                    fontWeight: FontWeight.w700,
                    color: selected ? colors.onPrimary : colors.primary,
                  ),
                ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: AppType.caption,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            color: color,
          ),
        ),
      ),
    );
  }
}
