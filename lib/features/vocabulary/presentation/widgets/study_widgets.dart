import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// 학습 · 테스트 화면이 같이 쓰는 조각 (AD-15). 화면마다 배치가 제각각이던 것을 한 모양으로 맞춘다.

/// 정답 · 오답 표시 면 (새 시안): 연한 초록(accent-bg) / 위험 면(danger-bg).
/// 다크 토큰도 같은 역할로 정의돼 있어 글자 대비가 유지된다.
Color studyFill(ColorScheme colors, {required bool correct}) =>
    correct ? colors.primaryContainer : colors.errorContainer;

/// 시작 화면 맨 위: 단어장 이름과 한 줄 설명.
class StudySetupHeader extends StatelessWidget {
  const StudySetupHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: AppTokens.space4),
        Text(subtitle, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

/// 방식 고르기: 제목 + 분할 버튼 + 설명을 카드 하나에 모은다.
class StudyModeCard<T> extends StatelessWidget {
  const StudyModeCard({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.hint,
    required this.onChanged,
    this.notes = const [],
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final String hint;
  final ValueChanged<T> onChanged;

  /// 설명 아래에 덧붙이는 안내 (오류 색 · 일반 색).
  final List<StudyNote> notes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppCard.flat(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.testMode, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppTokens.space12),
          AppSegmented<T>(
            values: values,
            selected: selected,
            label: label,
            onChanged: onChanged,
          ),
          const SizedBox(height: AppTokens.space12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Text(
              hint,
              key: ValueKey(hint),
              style: theme.textTheme.bodySmall,
            ),
          ),
          for (final note in notes) ...[
            const SizedBox(height: AppTokens.space8),
            Text(
              note.text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: note.error ? theme.colorScheme.error : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class StudyNote {
  const StudyNote(this.text, {this.error = false});

  final String text;
  final bool error;
}
