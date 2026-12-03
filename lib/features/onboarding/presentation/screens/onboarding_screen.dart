import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/router.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../language/presentation/view_models/target_language_view_model.dart';
import '../../../language/presentation/widgets/language_list.dart';
import '../../../settings/di.dart';
import '../../../../app/theme/app_type.dart';

/// 온보딩 (S-01, FL-01): 소개 3장 + 대상 언어 선택 → 권한 안내.
/// 고른 대상 언어는 바로 저장하고, 시작하면 완료 표시를 남겨 다음부터 건너뛴다.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _pageCount = 5;
  static const _introCount = 4;

  final _controller = PageController();
  int _page = 0;

  bool get _isLanguagePage => _page == _pageCount - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_isLanguagePage) {
      await ref.read(completeOnboardingProvider)();
      if (mounted) context.go(AppRoutes.permission);
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _skipToLanguage() => _controller.animateToPage(
    _pageCount - 1,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final targetLanguage =
        ref.watch(targetLanguageViewModelProvider).value ?? 'ko';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Align(
                alignment: Alignment.centerRight,
                child: _isLanguagePage
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: AppButton.text(
                          onPressed: _skipToLanguage,
                          label: l10n.commonSkip,
                        ),
                      ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (page) => setState(() => _page = page),
                children: [
                  _IntroPage(
                    icon: Symbols.translate_rounded,
                    pastel: AppPastel.mint,
                    title: l10n.onboardingIntro1Title,
                    highlight: l10n.onboardingIntro1Highlight,
                    body: l10n.onboardingIntro1Body,
                  ),
                  _IntroPage(
                    icon: Symbols.crop_free_rounded,
                    pastel: AppPastel.sky,
                    title: l10n.onboardingIntro2Title,
                    highlight: l10n.onboardingIntro2Highlight,
                    body: l10n.onboardingIntro2Body,
                  ),
                  _IntroPage(
                    icon: Symbols.menu_book_rounded,
                    pastel: AppPastel.lilac,
                    title: l10n.onboardingIntro3Title,
                    highlight: l10n.onboardingIntro3Highlight,
                    body: l10n.onboardingIntro3Body,
                  ),
                  _IntroPage(
                    icon: Symbols.style_rounded,
                    pastel: AppPastel.butter,
                    title: l10n.onboardingIntro4Title,
                    highlight: l10n.onboardingIntro4Highlight,
                    body: l10n.onboardingIntro4Body,
                  ),
                  _LanguagePage(
                    selectedCode: targetLanguage,
                    onSelected: (code) => ref
                        .read(targetLanguageViewModelProvider.notifier)
                        .select(code),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.space24,
                16,
                AppTokens.space24,
                28,
              ),
              child: Column(
                children: [
                  _PageDots(count: _pageCount, current: _page),
                  const SizedBox(height: 20),
                  AppButton(
                    height: AppTokens.largeButtonHeight,
                    // 시안: 소개 마지막 장은 "시작하기", 언어 선택부터는 "다음".
                    label: _page == _introCount - 1
                        ? l10n.onboardingStart
                        : l10n.commonNext,
                    trailingIcon: Symbols.arrow_forward_rounded,
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 소개 한 장 (새 시안 "온보딩"): 수채화 번짐 원 위 휴대폰 모형(글 줄 + 파스텔 번역 칸) → 큰 제목(한 단어 초록) → 설명.
class _IntroPage extends StatelessWidget {
  const _IntroPage({
    required this.icon,
    required this.pastel,
    required this.title,
    required this.highlight,
    required this.body,
  });

  final IconData icon;
  final AppPastel pastel;
  final String title;
  final String highlight;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(
              child: _PhoneArt(icon: icon, pastel: pastel),
            ),
          ),
          AccentTitle(
            text: title,
            highlight: highlight,
            style: theme.textTheme.headlineLarge?.copyWith(
              fontSize: AppType.headline,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppTokens.space8),
        ],
      ),
    );
  }
}

/// 온보딩 그림: 민트 · 복숭아 · 하늘 번짐 원 + 흰 휴대폰 모형 안에 파스텔 칸 하나.
class _PhoneArt extends StatelessWidget {
  const _PhoneArt({required this.icon, required this.pastel});

  final IconData icon;
  final AppPastel pastel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final style = tokens.pastel(pastel);
    Color wash(AppPastel p) => tokens.pastel(p).solid;

    Widget line(double factor) => FractionallySizedBox(
      widthFactor: factor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: 8,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );

    return SizedBox(
      width: 300,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final (p, a) in [
            (AppPastel.mint, const Alignment(-0.4, -0.4)),
            (AppPastel.peach, const Alignment(0.5, -0.3)),
            (AppPastel.sky, const Alignment(0.1, 0.6)),
          ])
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: a,
                    radius: 0.6,
                    colors: [wash(p), wash(p).withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          Container(
            width: 176,
            height: 280,
            padding: const EdgeInsets.fromLTRB(14, 22, 14, 14),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(26),
              border: tokens.usesBorders
                  ? Border.all(color: colors.outline)
                  : null,
              boxShadow: tokens.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                line(0.8),
                const SizedBox(height: 10),
                line(1),
                const SizedBox(height: 10),
                line(0.6),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: style.surface,
                    borderRadius: BorderRadius.circular(AppTokens.radiusS),
                    boxShadow: style.shadow,
                  ),
                  child: Icon(icon, color: style.text, size: 28),
                ),
                const SizedBox(height: 14),
                line(1),
                const SizedBox(height: 10),
                line(0.8),
                const SizedBox(height: 10),
                line(0.6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguagePage extends StatelessWidget {
  const _LanguagePage({required this.selectedCode, required this.onSelected});

  final String selectedCode;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.pagePadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AccentTitle(
                text: l10n.onboardingLanguageTitle,
                highlight: l10n.onboardingLanguageHighlight,
                style: theme.textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.onboardingLanguageBody,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: LanguageList(
            selectedCode: selectedCode,
            onSelected: (language) => onSelected(language.code),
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
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == current ? 24 : 8,
            height: 8,
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: i == current ? context.tokens.accentFill : colors.outline,
            ),
          ),
      ],
    );
  }
}
