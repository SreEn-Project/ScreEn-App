import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../language/domain/entities/supported_language.dart';
import '../../../language/presentation/widgets/language_list.dart';
import '../view_models/wordbooks_view_model.dart';
import '../../../../app/theme/app_type.dart';

/// 단어장 아이콘 고르기 목록 (시안 "새 단어장": 책 · 모자 · 비행기 · 가방 · 게임 · 식사).
const wordbookIcons = <String, IconData>{
  'book': LucideIcons.bookOpen,
  'school': LucideIcons.graduationCap,
  'travel': LucideIcons.plane,
  'work': LucideIcons.briefcase,
  'game': LucideIcons.gamepad2,
  'food': LucideIcons.utensils,
};

/// 새 단어장 · 단어장 편집 (시안 "새 단어장" · "단어장 편집", 전체 화면).
/// 이름 · 색(파스텔 6) · 아이콘(6) · 태그(언어) + 아래 고정 "만들기 / 저장" 바.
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
  String _icon = 'book';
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
    _icon = book.icon ?? 'book';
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

    Widget label(String text, {double top = 14}) => Padding(
      padding: EdgeInsets.fromLTRB(AppTokens.pagePadding, top, 20, 6),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          fontSize: AppType.caption,
          fontWeight: FontWeight.w700,
          color: colors.primary,
        ),
      ),
    );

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
                  label(l10n.wordbookFieldName),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.pagePadding,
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
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      child: Text(
                        l10n.vocabNameTaken,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),
                  label(l10n.wordbookFieldColor),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final p in AppPastel.values)
                          Pressable(
                            onTap: () => setState(() => _color = p.index),
                            semanticLabel: p.name,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                gradient: tokens.pastel(p).surface,
                                borderRadius: BorderRadius.circular(
                                  AppTokens.radiusButton,
                                ),
                                border: Border.all(
                                  color: _color == p.index
                                      ? tokens.accentFill
                                      : colors.surface,
                                  width: 2.5,
                                ),
                              ),
                              child: _color == p.index
                                  ? Icon(
                                      Symbols.check_rounded,
                                      color: tokens.pastel(p).text,
                                    )
                                  : null,
                            ),
                          ),
                      ],
                    ),
                  ),
                  label(l10n.wordbookFieldIcon, top: 2),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final entry in wordbookIcons.entries)
                          Pressable(
                            onTap: () => setState(() => _icon = entry.key),
                            semanticLabel: entry.key,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: colors.surfaceContainer,
                                borderRadius: BorderRadius.circular(
                                  AppTokens.radiusButton,
                                ),
                                border: Border.all(
                                  color: _icon == entry.key
                                      ? tokens.accentFill
                                      : colors.surface,
                                  width: 2.5,
                                ),
                              ),
                              child: Icon(
                                entry.value,
                                size: 22,
                                color: colors.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  AppSectionBand(l10n.wordbookSectionTag),
                  AppTileGroup(
                    children: [
                      AppListTile(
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
            _FormBar(
              label: _editing ? l10n.vocabSave : l10n.vocabCreate,
              onPressed: _name.text.trim().isEmpty || _busy ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// 아래 고정 바: 흰 면 + 위 선 + 위로 퍼지는 그림자 + 큰 초록 버튼 (시안 "만들기 / 저장").
class _FormBar extends StatelessWidget {
  const _FormBar({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.pagePadding,
        AppTokens.space12,
        AppTokens.pagePadding,
        AppTokens.space16,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: barLineColor(colors))),
        boxShadow: [
          for (final s in context.tokens.barShadow)
            s.copyWith(offset: Offset(s.offset.dx, -s.offset.dy)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: AppButton(label: label, height: 52, onPressed: onPressed),
      ),
    );
  }
}
