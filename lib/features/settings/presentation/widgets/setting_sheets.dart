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
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.pagePadding,
              0,
              AppTokens.pagePadding,
              AppTokens.space8,
            ),
            child: Text(
              title,
              style: Theme.of(sheetContext).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          for (final c in choices)
            AppListTile(
              title: c.label,
              subtitle: c.hint,
              selected: c.value == selected,
              onTap: () => Navigator.of(sheetContext).pop(c.value),
            ),
        ],
      ),
    ),
  );
}

/// 숫자 하나를 슬라이더로 고르는 시트 (시안 "플로팅 버튼 크기" · "투명도"): 큰 값 + 슬라이더 + 양 끝 값 + 확인.
Future<int?> showSettingSliderSheet(
  BuildContext context, {
  required String title,
  required int value,
  required int min,
  required int max,
  required int step,
  required String Function(int) format,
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
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.pagePadding,
              0,
              AppTokens.pagePadding,
              AppTokens.pagePadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                Center(
                  child: Text(
                    format(current),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                AppSlider(
                  value: current.toDouble(),
                  min: min.toDouble(),
                  max: max.toDouble(),
                  divisions: (max - min) ~/ step,
                  onChanged: (v) => setState(() => current = v.round()),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(format(min), style: theme.textTheme.bodySmall),
                    Text(format(max), style: theme.textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: AppTokens.space16),
                AppButton(
                  label: l10n.settingsSheetConfirm,
                  onPressed: () => Navigator.of(sheetContext).pop(current),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
