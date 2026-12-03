import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_type.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/vocabulary.dart';
import '../../domain/entities/word_test.dart';
import '../../domain/usecases/vocabulary_usecases.dart';
import '../view_models/word_test_view_model.dart';
import '../widgets/study_session.dart';
import '../widgets/study_widgets.dart';

/// 암기 테스트 (L-03, AD-09): 방식 고르기 → 한 문제씩 풀고 바로 정답 확인 → 점수와 틀린 단어.
class WordTestScreen extends ConsumerWidget {
  const WordTestScreen({super.key, required this.selection});

  final WordbookSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(wordTestViewModelProvider(selection)).value;

    if (state == null) {
      return AppPage(title: l10n.testTitle, children: const []);
    }
    return switch (state.phase) {
      WordTestPhase.setup => _Setup(selection: selection, state: state),
      WordTestPhase.running => _Running(selection: selection, state: state),
      WordTestPhase.finished => _Result(selection: selection, state: state),
    };
  }
}

/// 화면 아래에 고정하는 버튼 영역.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.pagePadding,
        AppTokens.space8,
        AppTokens.pagePadding,
        AppTokens.space16,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _Setup extends ConsumerWidget {
  const _Setup({required this.selection, required this.state});

  final WordbookSelection selection;
  final WordTestState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(wordTestViewModelProvider(selection).notifier);
    final book = state.book;
    final count = book?.wordCount ?? 0;
    final questionCount = count < CreateWordTest.maxQuestions
        ? count
        : CreateWordTest.maxQuestions;

    return AppPage(
      title: l10n.testTitle,
      bottom: _BottomBar(
        children: [
          AppButton(
            label: l10n.testStart,
            onPressed: count == 0 ? null : model.start,
          ),
        ],
      ),
      children: [
        StudySetupHeader(
          icon: Symbols.menu_book_rounded,
          title: selection.isWrongBook
              ? l10n.learnWrongBook
              : (book?.name ?? ''),
          subtitle: l10n.testQuestionCount(questionCount),
        ),
        const SizedBox(height: AppTokens.sectionGap),
        StudyModeCard<WordTestMode>(
          values: const [WordTestMode.choice, WordTestMode.typing],
          selected: state.mode,
          label: (m) => m == WordTestMode.choice
              ? l10n.testModeChoice
              : l10n.testModeTyping,
          hint: state.mode == WordTestMode.choice
              ? l10n.testModeChoiceHint
              : l10n.testModeTypingHint,
          onChanged: model.setMode,
          notes: [
            if (!state.choiceAvailable)
              StudyNote(
                l10n.testChoiceUnavailable(CreateWordTest.minWordsForChoice),
                error: true,
              ),
            if (state.failedToStart)
              StudyNote(l10n.testCannotStart, error: true),
          ],
        ),
      ],
    );
  }
}

class _Running extends ConsumerStatefulWidget {
  const _Running({required this.selection, required this.state});

  final WordbookSelection selection;
  final WordTestState state;

  @override
  ConsumerState<_Running> createState() => _RunningState();
}

class _RunningState extends ConsumerState<_Running> {
  final _input = TextEditingController();
  int _shake = 0;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_Running old) {
    super.didUpdateWidget(old);
    // 다음 문제로 넘어가면 입력창을 비운다.
    if (old.state.index != widget.state.index) _input.clear();
    // 답을 낸 순간: 맞으면 가볍게, 틀리면 묵직하게 진동하고 틀린 카드가 흔들린다.
    if (!old.state.revealed && widget.state.revealed) {
      if (widget.state.lastAnswer?.correct ?? false) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.heavyImpact();
        _shake++;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final state = widget.state;
    final model = ref.read(
      wordTestViewModelProvider(widget.selection).notifier,
    );
    final question = state.current;
    if (question == null) {
      return AppPage(title: l10n.testTitle, children: const []);
    }
    final revealed = state.revealed;
    final given = state.lastAnswer?.answer;
    final correct = state.lastAnswer?.correct ?? false;
    final isLast = state.index + 1 >= state.questions.length;
    final typing = question.mode == WordTestMode.typing;

    Widget choice(String text) {
      final isAnswer = revealed && text == question.meaning;
      final isWrong = revealed && text == given && !isAnswer;
      return ShakeEffect(
        trigger: isWrong ? _shake : 0,
        child: Pressable(
          onTap: revealed ? null : () => model.submit(text),
          scale: 0.99,
          child: Container(
            color: revealed && (isAnswer || isWrong)
                ? studyFill(colors, correct: isAnswer)
                : null,
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.pagePadding,
              vertical: 14,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    isAnswer ? l10n.testChoiceCorrect(text) : text,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: AppType.title,
                      fontWeight: FontWeight.w700,
                      color: isAnswer
                          ? colors.onPrimaryContainer
                          : isWrong
                          ? colors.error
                          : colors.onSurface,
                    ),
                  ),
                ),
                if (isAnswer)
                  const AppCheckDot(size: 22)
                else if (isWrong)
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.error,
                    ),
                    child: Icon(LucideIcons.x, size: 14, color: colors.onError),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final expected = question.expected;
    final note = theme.textTheme.bodySmall?.copyWith(fontSize: AppType.body);

    return Scaffold(
      body: SafeArea(
        child: AppHeaderColumn(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StudySessionHeader(
              progress:
                  (state.index + (revealed ? 1 : 0)) / state.questions.length,
              position: l10n.testProgress(
                state.index + 1,
                state.questions.length,
              ),
              countLabel: l10n.testCorrectLabel,
              count: state.correctCount,
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  StudyQuestionBand(
                    label: typing
                        ? l10n.testPromptMeaning
                        : l10n.testPromptWord,
                    text: question.prompt,
                  ),
                  if (typing) ...[
                    ValueListenableBuilder(
                      valueListenable: _input,
                      builder: (context, value, _) => _LetterBoxes(
                        expected: expected,
                        typed: revealed ? expected : value.text,
                        wrong: revealed && !correct,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 18),
                      child: Text(
                        !revealed
                            ? l10n.testLetterHint(
                                expected.characters.length,
                                expected.characters.first,
                              )
                            : correct
                            ? l10n.testCorrect
                            : l10n.testWrong(expected),
                        textAlign: TextAlign.center,
                        style: !revealed
                            ? note
                            : note?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: correct ? colors.primary : colors.error,
                              ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.pagePadding,
                      ),
                      child: ShakeEffect(
                        trigger: _shake,
                        child: AppTextField(
                          controller: _input,
                          hint: l10n.testAnswerHint,
                          autofocus: true,
                          enabled: !revealed,
                          highlighted: true,
                          textStyle: theme.textTheme.titleLarge?.copyWith(
                            fontSize: AppType.tile,
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
                          ),
                          onSubmitted: model.submit,
                        ),
                      ),
                    ),
                    if (!revealed)
                      Center(
                        child: Pressable(
                          onTap: () => model.submit(''),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Text(l10n.testSkip, style: note),
                          ),
                        ),
                      ),
                  ] else ...[
                    const SizedBox(height: 14),
                    AppRowSection(
                      title: l10n.testPickAnswer,
                      children: [
                        for (final text in question.choices) choice(text),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (revealed || typing)
              StudyBottom(
                child: AppButton(
                  label: !revealed
                      ? l10n.testSubmit
                      : isLast
                      ? l10n.testSeeResult
                      : l10n.testNext,
                  onPressed: revealed
                      ? model.next
                      : () => model.submit(_input.text),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 답 글자 칸 (시안 `.letters`): 글자 수만큼의 칸에 입력이 채워지고 다음 칸이 빛난다.
class _LetterBoxes extends StatelessWidget {
  const _LetterBoxes({
    required this.expected,
    required this.typed,
    required this.wrong,
  });

  final String expected;
  final String typed;
  final bool wrong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final letters = expected.characters.toList();
    final input = typed.characters.toList();
    // 긴 표현은 칸 대신 아래 입력칸만 쓴다.
    if (letters.length > 14) return const SizedBox(height: 28);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.pagePadding,
        28,
        AppTokens.pagePadding,
        8,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, letter) in letters.indexed) ...[
              if (i > 0) const SizedBox(width: AppTokens.space8),
              if (letter == ' ')
                const SizedBox(width: AppTokens.space12)
              else
                Container(
                  width: 42,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i < input.length
                        ? studyFill(colors, correct: !wrong)
                        : null,
                    borderRadius: BorderRadius.circular(AppTokens.radiusS),
                    border: Border.all(
                      width: 2,
                      color: wrong
                          ? colors.error
                          : i <= input.length
                          ? colors.tertiary
                          : quietLineColor(colors),
                    ),
                  ),
                  child: Text(
                    i < input.length ? input[i] : '',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: AppType.heading,
                      fontWeight: FontWeight.w700,
                      color: wrong ? colors.error : colors.onPrimaryContainer,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Result extends ConsumerWidget {
  const _Result({required this.selection, required this.state});

  final WordbookSelection selection;
  final WordTestState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final model = ref.read(wordTestViewModelProvider(selection).notifier);
    StudyResultWord item(WordTestAnswer a) => StudyResultWord(
      wordId: a.question.wordId,
      wordbookId: a.question.wordbookId,
      word: a.question.word,
      meaning: a.question.meaning,
      note: a.correct || a.answer.trim().isEmpty
          ? null
          : l10n.testYourAnswer(a.answer.trim()),
    );
    final wrong = state.wrongAnswers;
    return StudyResultView(
      score: state.correctCount,
      total: state.questions.length,
      correct: [
        for (final a in state.answers)
          if (a.correct) item(a),
      ],
      wrong: [for (final a in wrong) item(a)],
      retryLabel: wrong.isEmpty ? l10n.testRetry : l10n.testRetryWrong,
      onRetry: wrong.isEmpty ? model.retry : model.retryWrong,
    );
  }
}
