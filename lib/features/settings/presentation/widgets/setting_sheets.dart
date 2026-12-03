import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// 값 하나를 고르는 항목 (시안 "기본 캡처 모드" · "결과 표시 방식" 등).
class SettingChoice<T> {
  const SettingChoice(this.value, this.label, {this.hint});

  final T value;
  final String label;
  final String? hint;
}

/// 번역 설정의 선택 시트: 제목 + 항목(제목 · 설명 · 고른 표시). 항목을 누르면 바로 고르고 닫는다.
Future<T?> showSettingChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<SettingChoice<T>> choices,
  required T selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (sheetContext) => SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppTokens.space16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSheetTitle(title),
          AppSheetChoices<SettingChoice<T>>(
            values: choices,
            selected: choices.firstWhere(
              (c) => c.value == selected,
              orElse: () => choices.first,
            ),
            title: (c) => c.label,
            hint: (c) => c.hint,
            onSelected: (c) => Navigator.of(sheetContext).pop(c.value),
          ),
        ],
      ),
    ),
  );
}

/// 숫자 하나를 슬라이더로 고르는 시트 (시안 "플로팅 버튼 크기" · "투명도"): 버튼 미리보기 + 큰 값 + 슬라이더 +
/// 양 끝 값 + 확인. [preview]는 고른 값에서 미리 보일 버튼의 (지름, 불투명도)를 정한다.
Future<int?> showSettingSliderSheet(
  BuildContext context, {
  required String title,
  required int value,
  required int min,
  required int max,
  required int step,
  required String Function(int) format,
  required (double, double) Function(int) preview,
}) {
  return showModalBottomSheet<int>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (sheetContext) {
      var current = value;
      return StatefulBuilder(
        builder: (context, setState) {
          final l10n = AppLocalizations.of(context);
          final theme = Theme.of(context);
          final (size, opacity) = preview(current);
          return Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.pagePadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSheetTitle(title),
                _Padded(AppFloatingPreview(size: size, opacity: opacity)),
                const SizedBox(height: AppTokens.space12),
                Center(
                  child: Text(
                    format(current),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                _Padded(
                  AppSlider(
                    value: current.toDouble(),
                    min: min.toDouble(),
                    max: max.toDouble(),
                    divisions: (max - min) ~/ step,
                    onChanged: (v) => setState(() => current = v.round()),
                  ),
                ),
                _Padded(
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(format(min), style: theme.textTheme.bodySmall),
                      Text(format(max), style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                _Padded(
                  AppButton(
                    label: l10n.settingsSheetConfirm,
                    onPressed: () => Navigator.of(sheetContext).pop(current),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _Padded extends StatelessWidget {
  const _Padded(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppTokens.pagePadding),
    child: child,
  );
}
