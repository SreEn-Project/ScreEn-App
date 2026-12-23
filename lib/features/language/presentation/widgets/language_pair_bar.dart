import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/domain/entities/translator_settings.dart';
import '../../../settings/presentation/view_models/quick_languages_view_model.dart';
import '../../domain/entities/supported_language.dart';
import '../view_models/target_language_view_model.dart';

/// 번역할 언어 ⇄ 번역될 언어 (시안 "설정" · "번역 설정" · "언어").
/// 칸을 누르면 바로 아래에 빠른 언어 목록이 뜬다. 번역할 언어에는 "자동 감지"가 맨 앞에 있고,
/// 자동 감지일 때는 서로 바꿀 수 없다 (플로팅 버튼 메뉴와 같은 규칙).
class LanguagePairBar extends ConsumerWidget {
  const LanguagePairBar({
    super.key,
    this.showChevron = true,
    this.padding,
    this.inGroup = false,
  });

  /// 옅은 면(행 묶음) 안에 둘 때: 칸을 흰색으로 그려 구분한다.
  final bool inGroup;

  final bool showChevron;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final source =
        ref.watch(sourceLanguageViewModelProvider).value ?? sourceLanguageAuto;
    final target = ref.watch(targetLanguageViewModelProvider).value ?? 'ko';
    final quick =
        ref.watch(quickLanguagesViewModelProvider).value ??
        defaultQuickLanguages;
    final sourceModel = ref.read(sourceLanguageViewModelProvider.notifier);
    final targetModel = ref.read(targetLanguageViewModelProvider.notifier);

    String name(String code) => code == sourceLanguageAuto
        ? l10n.sourceAuto
        : SupportedLanguage.byCode(code).nativeName;

    return Padding(
      padding:
          padding ??
          const EdgeInsets.symmetric(
            horizontal: AppTokens.pagePadding,
            vertical: AppTokens.rowPaddingV,
          ),
      child: Row(
        children: [
          Expanded(
            child: _LanguageBox(
              label: l10n.pairSource,
              value: name(source),
              selected: source,
              codes: [
                sourceLanguageAuto,
                ...quick,
                if (source != sourceLanguageAuto && !quick.contains(source))
                  source,
              ],
              name: name,
              showChevron: showChevron,
              inGroup: inGroup,
              onSelected: sourceModel.select,
            ),
          ),
          const SizedBox(width: AppTokens.space8),
          Pressable(
            scale: 0.92,
            semanticLabel: l10n.pairSwap,
            onTap: source == sourceLanguageAuto
                ? null
                : () async {
                    await sourceModel.select(target);
                    await targetModel.select(source);
                  },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(AppTokens.radiusS),
              ),
              child: Icon(
                LucideIcons.arrowRightLeft,
                size: 20,
                color: colors.primary,
              ),
            ),
          ),
          const SizedBox(width: AppTokens.space8),
          Expanded(
            child: _LanguageBox(
              label: l10n.pairTarget,
              value: name(target),
              selected: target,
              codes: [...quick, if (!quick.contains(target)) target],
              name: name,
              showChevron: showChevron,
              inGroup: inGroup,
              onSelected: targetModel.select,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageBox extends StatefulWidget {
  const _LanguageBox({
    required this.label,
    required this.value,
    required this.selected,
    required this.codes,
    required this.name,
    required this.showChevron,
    required this.inGroup,
    required this.onSelected,
  });

  final String label;
  final String value;
  final String selected;
  final List<String> codes;
  final String Function(String) name;
  final bool showChevron;
  final bool inGroup;
  final ValueChanged<String> onSelected;

  @override
  State<_LanguageBox> createState() => _LanguageBoxState();
}

class _LanguageBoxState extends State<_LanguageBox> {
  bool _open = false;

  Future<void> _choose() async {
    final box = context.findRenderObject()! as RenderBox;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(
      Offset(0, box.size.height + 10),
      ancestor: overlay,
    );
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    setState(() => _open = true);
    final picked = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        origin.dx,
        origin.dy,
        overlay.size.width - origin.dx - box.size.width,
        0,
      ),
      constraints: BoxConstraints.tightFor(width: box.size.width + 28),
      color: colors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      menuPadding: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusM),
        // 다크는 그림자가 안 보여 구분선으로 경계를 나눈다.
        side: context.tokens.usesBorders
            ? BorderSide(color: colors.outline)
            : BorderSide.none,
      ),
      items: [
        for (final code in widget.codes)
          PopupMenuItem<String>(
            value: code,
            height: 46,
            padding: EdgeInsets.zero,
            child: Container(
              height: 46,
              color: code == widget.selected ? colors.primaryContainer : null,
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.name(code),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: AppType.title,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (code == widget.selected)
                    Icon(LucideIcons.check, size: 18, color: colors.primary),
                ],
              ),
            ),
          ),
      ],
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (picked != null) widget.onSelected(picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Pressable(
      onTap: _choose,
      scale: 0.97,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: _open
              ? colors.primaryContainer
              : widget.inGroup
              ? colors.surface
              : colors.surfaceContainer,
          borderRadius: BorderRadius.circular(AppTokens.radiusM),
          border: Border.all(
            color: _open ? colors.tertiary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.label,
                    maxLines: 1,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: AppType.micro,
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: AppType.titleL,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.showChevron)
              Icon(
                _open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                size: 16,
                color: colors.primary,
              ),
          ],
        ),
      ),
    );
  }
}
