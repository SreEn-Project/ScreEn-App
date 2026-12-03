import 'package:flutter/material.dart';

/// [query]와 맞는 부분을 연초록 면 + 초록 글자로 칠한 글자 (시안 "검색 결과" `mark`).
class HighlightText extends StatelessWidget {
  const HighlightText({
    super.key,
    required this.text,
    this.query = '',
    this.style,
    this.trailing,
  });

  final String text;
  final String query;
  final TextStyle? style;

  /// 글자 뒤에 이어 붙이는 것 (발음).
  final InlineSpan? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final q = query.trim();
    final at = q.isEmpty ? -1 : text.toLowerCase().indexOf(q.toLowerCase());
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          if (at < 0)
            TextSpan(text: text)
          else ...[
            TextSpan(text: text.substring(0, at)),
            TextSpan(
              text: text.substring(at, at + q.length),
              style: TextStyle(
                color: colors.primary,
                backgroundColor: colors.primaryContainer,
              ),
            ),
            TextSpan(text: text.substring(at + q.length)),
          ],
          ?trailing,
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
