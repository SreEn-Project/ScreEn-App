import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../language/domain/entities/supported_language.dart';
import '../../../language/presentation/widgets/language_list.dart';
import '../view_models/wordbooks_view_model.dart';

/// 단어장 아이콘 고르기 목록 (시안 "새 단어장": 책 · 모자 · 비행기 · 가방 · 게임 · 식사).
const wordbookIcons = <String, IconData>{
  'book': LucideIcons.bookOpen,
  'school': LucideIcons.graduationCap,
  'travel': LucideIcons.plane,
  'work': LucideIcons.briefcase,
  'game': LucideIcons.gamepad2,
  'food': LucideIcons.utensils,
};

/// 색 칸을 보여 주는 순서 (시안: 민트 · 라일락 · 피치 · 하늘 · 버터 · 장미). 저장하는 번호는 그대로다.
const _swatchOrder = [
  AppPastel.mint,
  AppPastel.lilac,
  AppPastel.peach,
  AppPastel.sky,
  AppPastel.butter,
  AppPastel.rose,
];

/// 새 단어장 · 단어장 편집 (시안 "새 단어장" · "단어장 편집", 전체 화면).
/// 이름 · 색(파스텔 6) · 아이콘(6, 선택 안 해도 됨) · 태그(언어) + 아래 고정 "만들기 / 저장" 바.
/// [wordbookId]가 있으면 편집, 없으면 새로 만든다.
class WordbookFormScreen extends ConsumerStatefulWidget {
  const WordbookFormScreen({super.key, this.wordbookId});

  final int? wordbookId;

  @override
  ConsumerState<WordbookFormScreen> createState() => _WordbookFormScreenState();
}

class _WordbookFormScreenState extends ConsumerState<WordbookFormScreen> {
  final _name = TextEditingController();
  int _color = 0;

  /// 아이콘은 고르지 않아도 된다 (null). 새 단어장은 고르지 않은 채 시작한다.
  String? _icon;
  String? _language;
  bool _loaded = false;
  bool _busy = false;
  bool _nameTaken = false;

  bool get _editing => widget.wordbookId != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _load() {
    if (_loaded || !_editing) return;
    final book = ref
        .read(wordbooksViewModelProvider)
        .value
        ?.where((b) => b.id == widget.wordbookId)
        .firstOrNull;
    if (book == null) return;
    _loaded = true;
    _name.text = book.name;
    _color = (book.color ?? 0).clamp(0, 5);
    _icon = book.icon;
    _language = book.language;
  }

  Future<void> _pickLanguage() async {
    final l10n = AppLocalizations.of(context);
    final code = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.of(sheetContext).size.height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.pagePadding,
                0,
                AppTokens.pagePadding,
                AppTokens.space12,
              ),
              child: Text(
                l10n.wordbookTagLanguage,
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
            ),
            Expanded(
              child: LanguageList(
                selectedCode: _language ?? '',
                onSelected: (language) =>
                    Navigator.of(sheetContext).pop(language.code),
              ),
            ),
          ],
        ),
      ),
    );
    if (code != null && mounted) setState(() => _language = code);
  }

  Future<void> _submit() async {
    final model = ref.read(wordbooksViewModelProvider.notifier);
    final name = _name.text.trim();
    if (name.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _nameTaken = false;
    });
    int? id = widget.wordbookId;
    if (id == null) {
      final created = await model.create(name);
      if (created == null) {
        setState(() {
          _busy = false;
          _nameTaken = true;
        });
        return;
      }
      id = created.id;
    } else {
      final ok = await model.rename(id, name);
      if (!ok) {
        setState(() {
          _busy = false;
          _nameTaken = true;
        });
        return;
      }
    }
    await model.saveStyle(id, color: _color, icon: _icon, language: _language);
    if (mounted) context.pop(id);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(wordbooksViewModelProvider);
    _load();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tokens = context.tokens;
    final locale = Localizations.localeOf(context).languageCode;
    final languageName = _language == null
        ? l10n.wordbookTagNone
        : SupportedLanguage.byCode(_language!).displayName(locale);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AppHeaderColumn(
          children: [
            AppHeader(
              title: _editing ? l10n.wordbookEditTitle : l10n.vocabNewBook,
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  AppFormLabel(l10n.wordbookFieldName),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.formInset,
                    ),
                    child: AppTextField(
                      controller: _name,
                      hint: l10n.vocabNameHint,
                      maxLength: 30,
                      autofocus: !_editing,
                      onChanged: (_) => setState(() => _nameTaken = false),
                    ),
                  ),
                  if (_nameTaken)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(40, 4, 40, 0),
                      child: Text(
                        l10n.vocabNameTaken,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),
                  AppFormLabel(l10n.wordbookFieldColor),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(40, 6, 40, 14),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final p in _swatchOrder)
                          _Swatch(
                            selected: _color == p.index,
                            semanticLabel: p.name,
                            gradient: tokens.pastel(p).surface,
                            icon: _color == p.index ? LucideIcons.check : null,
                            onTap: () => setState(() => _color = p.index),
                          ),
                      ],
                    ),
                  ),
                  AppFormLabel(
                    l10n.wordbookFieldIcon,
                    padding: const EdgeInsets.fromLTRB(40, 2, 40, 6),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(40, 6, 40, 14),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final entry in wordbookIcons.entries)
                          _Swatch(
                            selected: _icon == entry.key,
                            semanticLabel: entry.key,
                            color: colors.surfaceContainer,
                            icon: entry.value,
                            // 고른 칸을 다시 누르면 해제된다.
                            onTap: () => setState(
                              () =>
                                  _icon = _icon == entry.key ? null : entry.key,
                            ),
                          ),
                      ],
                    ),
                  ),
                  AppSectionBand(l10n.wordbookSectionTag),
                  AppTileGroup(
                    children: [
                      AppSettingRow(
                        title: l10n.wordbookTagLanguage,
                        subtitle: l10n.wordbookTagLanguageHint,
                        value: languageName,
                        onTap: _pickLanguage,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            AppBottomBar(
              child: AppButton(
                label: _editing ? l10n.vocabSave : l10n.vocabCreate,
                height: 52,
                onPressed: _name.text.trim().isEmpty || _busy ? null : _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 색 · 아이콘 고르는 칸 (시안 `.sw8`): 44 · 모서리 14, 고른 칸은 바깥에 흰 3 + 초록 2 고리.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
    this.gradient,
    this.color,
    this.icon,
  });

  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;
  final Gradient? gradient;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      selected: selected,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          gradient: gradient,
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          boxShadow: selected
              ? [
                  BoxShadow(color: colors.tertiary, spreadRadius: 5),
                  BoxShadow(color: colors.surface, spreadRadius: 3),
                ]
              : null,
        ),
        child: icon == null
            ? null
            : Icon(icon, size: 22, color: colors.primary),
      ),
    );
  }
}
