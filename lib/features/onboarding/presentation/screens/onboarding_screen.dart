import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../language/domain/entities/supported_language.dart';
import '../../../language/presentation/view_models/target_language_view_model.dart';
import '../../../models/di.dart';
import '../../../models/domain/usecases/model_usecases.dart';
import '../../../settings/di.dart';
import '../../../settings/domain/entities/translator_settings.dart';
import '../../../settings/presentation/view_models/quick_languages_view_model.dart';
import '../widgets/onboarding_art.dart';
import '../widgets/onboarding_parts.dart';

/// 온보딩 (S-01, FL-01): 소개 4장 + 번역 언어 선택 → 권한 안내.
/// 고른 언어는 바로 저장하고, 다음으로 넘어가면 완료 표시를 남겨 다음부터 건너뛴다.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.startAtLanguage = false});

  /// 권한 안내에서 뒤로 왔을 때 언어 선택부터 보여 준다.
  final bool startAtLanguage;

  static const _introCount = 4;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _languagePage = OnboardingScreen._introCount;

  late int _page = widget.startAtLanguage ? _languagePage : 0;
  late final _controller = PageController(initialPage: _page);

  bool get _isLanguagePage => _page == _languagePage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _move(int page) => _controller.animateToPage(
    page,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );

  Future<void> _finish() async {
    await ref.read(completeOnboardingProvider)();
    // 고른 언어의 번역 모델을 Wi-Fi에서 미리 받는다. 기다리지 않고 백그라운드로 (#243).
    final settings = await ref.read(getSettingsProvider)();
    unawaited(
      ref.read(prefetchModelsProvider)(
        PrefetchModelsParams(
          sourceLanguage: settings.sourceLanguage,
          targetLanguage: settings.targetLanguage,
        ),
      ),
    );
    if (mounted) context.go(AppRoutes.permission);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final intros = [
      (
        l10n.onboardingIntro1Title,
        l10n.onboardingIntro1Highlight,
        l10n.onboardingIntro1Body,
      ),
      (
        l10n.onboardingIntro2Title,
        l10n.onboardingIntro2Highlight,
        l10n.onboardingIntro2Body,
      ),
      (
        l10n.onboardingIntro3Title,
        l10n.onboardingIntro3Highlight,
        l10n.onboardingIntro3Body,
      ),
      (
        l10n.onboardingIntro4Title,
        l10n.onboardingIntro4Highlight,
        l10n.onboardingIntro4Body,
      ),
    ];

    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _move(_page - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OnboardingTop(
                onBack: _page == 0 ? null : () => _move(_page - 1),
                onSkip: _isLanguagePage ? _finish : () => _move(_languagePage),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    for (final (i, (title, highlight, body)) in intros.indexed)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: Center(child: OnboardingArt(i))),
                          OnboardingHeading(
                            title: title,
                            highlight: highlight,
                            body: body,
                          ),
                          const SizedBox(height: 22),
                        ],
                      ),
                    const _LanguagePage(),
                  ],
                ),
              ),
              OnboardingBottom(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!_isLanguagePage) ...[
                      _PageDots(
                        count: OnboardingScreen._introCount,
                        current: _page,
                      ),
                      const SizedBox(height: 22),
                    ],
                    AppButton(
                      height: AppTokens.largeButtonHeight,
                      // 시안: 소개 마지막 장은 "시작하기", 나머지는 "다음".
                      label: _page == OnboardingScreen._introCount - 1
                          ? l10n.onboardingStart
                          : l10n.commonNext,
                      onPressed: _isLanguagePage
                          ? _finish
                          : () => _move(_page + 1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 번역 언어 선택 (시안 "OnboardLang"): 원문 · 번역 칸 + 언어 줄 목록.
class _LanguagePage extends ConsumerWidget {
  const _LanguagePage();

  /// 시안에 있는 언어를 먼저 보여 주고 나머지가 이어진다.
  static const _first = ['ko', 'en', 'ja', 'zh', 'es'];

  Future<void> _pickSource(
    BuildContext context,
    WidgetRef ref,
    String selected,
    String Function(String) name,
  ) async {
    final quick =
        ref.read(quickLanguagesViewModelProvider).value ??
        defaultQuickLanguages;
    final picked = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => AppChoiceSheetBody(
        children: [
          AppSheetTitle(AppLocalizations.of(context).pairSource),
          AppSheetChoices<String>(
            values: [
              sourceLanguageAuto,
              ...quick,
              if (selected != sourceLanguageAuto && !quick.contains(selected))
                selected,
            ],
            selected: selected,
            title: name,
            onSelected: (code) => Navigator.of(sheet).pop(code),
          ),
        ],
      ),
    );
    if (picked != null) {
      await ref.read(sourceLanguageViewModelProvider.notifier).select(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final source =
        ref.watch(sourceLanguageViewModelProvider).value ?? sourceLanguageAuto;
    final target = ref.watch(targetLanguageViewModelProvider).value ?? 'ko';
    final languages = [
      for (final code in _first) SupportedLanguage.byCode(code),
      for (final l in SupportedLanguage.all)
        if (!_first.contains(l.code)) l,
    ];
    String name(String code) => code == sourceLanguageAuto
        ? l10n.sourceAuto
        : SupportedLanguage.byCode(code).nativeName;

    Widget box(String label, String value, VoidCallback? onTap) => Expanded(
      child: AppCard.elevated(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: AppType.caption,
              ),
            ),
            const SizedBox(height: AppTokens.space4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: AppType.titleL,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardingHeading(
          title: l10n.onboardingLanguageTitle,
          highlight: l10n.onboardingLanguageHighlight,
          body: l10n.onboardingLanguageBody,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.space24,
            18,
            AppTokens.space24,
            AppTokens.space12,
          ),
          child: Row(
            children: [
              box(
                l10n.onboardingSource,
                name(source),
                () => _pickSource(context, ref, source, name),
              ),
              const SizedBox(width: 10),
              box(l10n.onboardingTarget, name(target), null),
            ],
          ),
        ),
        AppSectionBand(l10n.onboardingLanguageSection),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.zero,
            itemCount: languages.length,
            separatorBuilder: (_, _) =>
                Container(height: 1, color: colors.outlineVariant),
            itemBuilder: (context, i) {
              final language = languages[i];
              final on = language.code == target;
              return Semantics(
                selected: on,
                child: Pressable(
                  scale: 0.99,
                  onTap: () => ref
                      .read(targetLanguageViewModelProvider.notifier)
                      .select(language.code),
                  child: Container(
                    height: 56,
                    color: on ? colors.primaryContainer : colors.surface,
                    padding: onboardingSide,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            language.nativeName,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: AppType.titleL,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (on) const AppRadioDot(selected: true),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 6),
            width: i == current ? 24 : 8,
            height: 8,
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: i == current
                  ? colors.tertiary
                  : colors.surfaceContainerHighest,
            ),
          ),
      ],
    );
  }
}
