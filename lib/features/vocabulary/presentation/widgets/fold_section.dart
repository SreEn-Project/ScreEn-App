import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';

/// 접고 펼 수 있는 묶음 (시안 "전체 단어" · "검색 결과" `details`):
/// 높이 56 회녹색 띠(초록 제목 13 + 개수 + 화살표) 아래에 행 묶음.
class FoldSection extends StatefulWidget {
  const FoldSection({
    super.key,
    required this.title,
    required this.children,
    this.count,
  });

  final String title;
  final int? count;
  final List<Widget> children;

  @override
  State<FoldSection> createState() => _FoldSectionState();
}

class _FoldSectionState extends State<FoldSection> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: _open ? 20 : AppTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onTap: () => setState(() => _open = !_open),
            scale: 1,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.pagePadding,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                border: Border.symmetric(
                  horizontal: BorderSide(color: colors.outline),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: AppType.body,
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                  ),
                  if (widget.count != null)
                    Text(
                      '${widget.count}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: AppType.body,
                      ),
                    ),
                  const SizedBox(width: 6),
                  Icon(
                    _open
                        ? Symbols.keyboard_arrow_down_rounded
                        : Symbols.chevron_right_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_open) AppTileGroup(children: widget.children),
        ],
      ),
    );
  }
}
