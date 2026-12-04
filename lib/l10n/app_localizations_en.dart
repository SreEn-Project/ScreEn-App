// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Screen Translate';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonDone => 'Done';

  @override
  String get commonOpenSettings => 'Open settings';

  @override
  String get commonAllowed => 'Allowed';

  @override
  String get commonNotAllowed => 'Required';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get onboardingIntro1Title => 'Translate what\'s on screen instantly';

  @override
  String get onboardingIntro1Highlight => 'instantly';

  @override
  String get onboardingIntro1Body =>
      'Pick an area over any app and see the translation right there.';

  @override
  String get onboardingIntro2Title => 'Pick just the part to translate';

  @override
  String get onboardingIntro2Highlight => 'Pick';

  @override
  String get onboardingIntro2Body =>
      'Drag to choose an area, or translate the whole screen at once.';

  @override
  String get onboardingIntro3Title => 'Save unknown words to a wordbook';

  @override
  String get onboardingIntro3Highlight => 'wordbook';

  @override
  String get onboardingIntro3Body =>
      'Save translated words with their meanings and examples.';

  @override
  String get onboardingLanguageTitle =>
      'Which language should we translate into?';

  @override
  String get onboardingLanguageHighlight => 'translate';

  @override
  String get onboardingLanguageBody => 'You can change this later in Settings.';

  @override
  String get languageSearchHint => 'Search languages';

  @override
  String get languageOcrUnsupported => 'Can\'t read as source';

  @override
  String get languageEmpty => 'No matching language';

  @override
  String get languagePickerTitle => 'Target language';

  @override
  String get permissionTitle => 'Permissions\nfor translation';

  @override
  String get permissionHighlight => 'Permissions';

  @override
  String get permissionBody =>
      'Used only while translating. Screen content never leaves your device.';

  @override
  String get permissionOverlayTitle => 'Display over other apps';

  @override
  String get permissionOverlayBody =>
      'Shows results over other apps (required)';

  @override
  String get permissionNotificationTitle => 'Notifications';

  @override
  String get permissionNotificationBody =>
      'Tells you the translation service is running';

  @override
  String get permissionAllow => 'Allow';

  @override
  String get permissionContinue => 'Next';

  @override
  String get permissionPending => 'Allow display over other apps to continue';

  @override
  String get homeGreeting => 'Hello';

  @override
  String get homeHeadline => 'Translate any screen';

  @override
  String get homeHeadlineHighlight => 'Translate';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeSettings => 'Settings';

  @override
  String get homeServiceStopped => 'Translation service is off';

  @override
  String get homeServiceRunning => 'Translation service is on';

  @override
  String get homeServiceHint =>
      'When started, a translate button floats over other apps';

  @override
  String get homeServiceRunningHint => 'Tap the translate button in any app';

  @override
  String get homeStart => 'Start translating';

  @override
  String get homeStop => 'Stop translating';

  @override
  String get homeStatusOff => 'Off';

  @override
  String get homeStatusOn => 'Running';

  @override
  String get homeStarting => 'Reopen consent prompt';

  @override
  String get homeStatusStarting => 'Waiting';

  @override
  String get homeStatusError => 'Error';

  @override
  String get homeServiceStartingHint =>
      'Tap \"Start now\" on the screen capture prompt';

  @override
  String get homeServiceErrorHint => 'Couldn\'t start. Please try again';

  @override
  String get homePermissionsNeeded => 'Allow permissions to start';

  @override
  String get homeSourceAuto => 'Auto-detect';

  @override
  String get homeSectionSetup => 'Translation setup';

  @override
  String get homeTargetLanguage => 'Target language';

  @override
  String get homeModels => 'Language models';

  @override
  String homeModelsReady(int count) {
    return '$count ready';
  }

  @override
  String homeModelsDownloading(int count) {
    return '$count downloading';
  }

  @override
  String get homeEngine => 'Engine';

  @override
  String get homeAreaHint =>
      'Long-press the floating button to change the capture area';

  @override
  String get navHome => 'Home';

  @override
  String get navLanguages => 'Languages';

  @override
  String get navSettings => 'Settings';

  @override
  String get languagesTitle => 'Languages';

  @override
  String get languagesSectionTarget => 'Translate into';

  @override
  String get languagesSectionDownload => 'Downloads';

  @override
  String get homeRecent => 'Recent';

  @override
  String get homeRecentSeeAll => 'See all';

  @override
  String get homeRecentFilterAll => 'All';

  @override
  String get homeRecentFilterToday => 'Today';

  @override
  String get homeRecentFilterWeek => 'This week';

  @override
  String get homeRecentEmpty => 'No translations yet';

  @override
  String get historyTitle => 'History';

  @override
  String get historySearchHint => 'Search original or translation';

  @override
  String get historyNoResult => 'No matching translations';

  @override
  String get historyDelete => 'Delete';

  @override
  String get historyClearAll => 'Clear all';

  @override
  String get historyClearConfirm => 'Delete all?';

  @override
  String get historyDetailTranslated => 'Translation';

  @override
  String get historyDetailOriginal => 'Original';

  @override
  String get historyCopy => 'Copy';

  @override
  String get historyCopied => 'Copied';

  @override
  String get captureModeFull => 'Full screen';

  @override
  String get captureModeRegion => 'Select area';

  @override
  String get captureModeFixed => 'Fixed area';

  @override
  String get engineMlKit => 'On-device';

  @override
  String get engineMlKitDetail => 'ML Kit · offline · free';

  @override
  String get engineGemini => 'My Gemini key';

  @override
  String get engineGeminiDetail =>
      'More natural AI translation · API key needed';

  @override
  String get engineGroq => 'My Groq key';

  @override
  String get engineGroqDetail => 'Fast AI translation (Llama) · API key needed';

  @override
  String get engineNeedsKey => 'Add an API key to use this';

  @override
  String get engineNeedsAge =>
      'Confirm you are 18 or older in AI translation setup';

  @override
  String get aiOrderTitle => 'First-choice engine';

  @override
  String get aiOrderDetail =>
      'If it hits a limit or fails, the other AI engine is tried, then ML Kit';

  @override
  String get aiOrderNone => 'Not set';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionTranslation => 'Translation';

  @override
  String get settingsTargetLanguage => 'Target language';

  @override
  String get settingsLanguageModels => 'Language models';

  @override
  String get settingsLanguageModelsDetail =>
      'Language files for on-device translation';

  @override
  String get settingsSectionEngine => 'Translation engine';

  @override
  String get settingsAiSetup => 'AI translation setup';

  @override
  String get settingsAiSetupDetail => 'Gemini · Groq API keys';

  @override
  String get apiKeyTitle => 'External AI keys';

  @override
  String get apiKeyHint => 'Paste your Gemini API key';

  @override
  String get apiKeyIntro =>
      'Get your own key from Google AI Studio and paste it here. It is encrypted and stored only on this device. Translated text is sent to Google; if anything fails, ML Kit takes over.';

  @override
  String get apiKeySave => 'Save key';

  @override
  String get apiKeyRemove => 'Remove key';

  @override
  String get apiKeyRegistered => 'A key is registered';

  @override
  String get apiKeySavedToast => 'Key saved';

  @override
  String get apiKeyRemovedToast => 'Key removed';

  @override
  String get apiKeyShow => 'Show';

  @override
  String get apiKeyHide => 'Hide';

  @override
  String get apiKeyTest => 'Test key';

  @override
  String get apiKeyTestOk => 'The key works';

  @override
  String apiKeyTestFailed(String reason) {
    return 'Rejected: $reason';
  }

  @override
  String get apiKeyHintGroq => 'Paste your Groq API key (gsk_...)';

  @override
  String get apiKeyIntroGroq =>
      'Get your own key from the Groq Console and paste it here. It is encrypted and stored only on this device. Translated text is sent to Groq; if anything fails, ML Kit takes over.';

  @override
  String get apiKeyGetGroq => 'Get a key from the Groq Console';

  @override
  String get apiKeyGet => 'Get a key from Google AI Studio';

  @override
  String get apiKeyPinTitle => 'Key PIN lock';

  @override
  String get apiKeyPinDetail =>
      'Ask for a 4-digit PIN before viewing, editing or deleting the key';

  @override
  String get apiKeyPinChange => 'Change PIN';

  @override
  String get apiKeyLockedTitle => 'API key is locked';

  @override
  String get apiKeyLockedBody => 'Enter your PIN to view or edit the key.';

  @override
  String get apiKeyUnlock => 'Enter PIN';

  @override
  String get apiKeyPinForgot => 'I forgot my PIN';

  @override
  String get pinEnterTitle => 'Enter PIN';

  @override
  String get pinEnterBody => 'Enter your 4-digit PIN.';

  @override
  String get pinCurrentTitle => 'Current PIN';

  @override
  String get pinNewTitle => 'Create a new PIN';

  @override
  String get pinNewBody => '4 digits to lock the key.';

  @override
  String get pinConfirmTitle => 'Enter PIN again';

  @override
  String get pinWrong => 'Wrong PIN';

  @override
  String get pinMismatch => 'Doesn\'t match the first PIN';

  @override
  String get pinResetTitle => 'Delete the key and reset?';

  @override
  String get pinResetBody =>
      'If you forgot the PIN, the saved API key and the PIN are deleted. You\'ll need to add the key again, and the AI engine goes back to ML Kit.';

  @override
  String get pinResetConfirm => 'Delete key and reset';

  @override
  String get pinCancel => 'Cancel';

  @override
  String get aiAgeTitle => 'I am 18 or older';

  @override
  String get aiAgeDetail =>
      'Under the Gemini and Groq terms, AI translation is only for people 18 or older. Confirm to turn it on.';

  @override
  String get aiNoticeTitle => 'About data sent';

  @override
  String get aiNoticeBody =>
      'When AI translation is on, the text read from your screen is sent to the AI provider you chose (Google Gemini or Groq). On the Gemini free tier, Google may use it to improve and review its services. Don\'t translate screens that show passwords or personal information.';

  @override
  String get aiOptionsTitle => 'Translation options';

  @override
  String get aiToneTitle => 'Tone';

  @override
  String get aiToneHint =>
      'Applies to AI translation only. Works best when the target language has formal and casual speech.';

  @override
  String get aiToneStandard => 'Default';

  @override
  String get aiToneFormal => 'Formal';

  @override
  String get aiToneInformal => 'Casual';

  @override
  String get aiGlossaryTitle => 'Glossary';

  @override
  String get aiGlossaryDetail =>
      'Always translates a term the way you set it. Only terms found in the text are sent to the AI.';

  @override
  String get aiGlossarySourceHint => 'Original (e.g. Mana)';

  @override
  String get aiGlossaryTargetHint => 'Translation (e.g. 마나)';

  @override
  String get aiGlossaryAdd => 'Add term';

  @override
  String get aiGlossaryRemove => 'Delete';

  @override
  String get aiGlossaryEmpty => 'No terms yet';

  @override
  String aiGlossaryFull(int max) {
    return 'You can add up to $max terms';
  }

  @override
  String get settingsSectionCapture => 'Capture';

  @override
  String get settingsDefaultCaptureMode => 'Default capture mode';

  @override
  String get settingsResetFixedRegion => 'Reset fixed area';

  @override
  String get settingsResetFixedRegionEmpty => 'No fixed area saved';

  @override
  String get settingsSectionDisplay => 'Display';

  @override
  String get settingsDisplayMode => 'Show results as';

  @override
  String get displayModeList => 'List';

  @override
  String get displayModeParagraph => 'Paragraph';

  @override
  String get displayModeOverlay => 'Over original';

  @override
  String get settingsButtonSize => 'Floating button size';

  @override
  String get settingsButtonOpacity => 'Floating button opacity';

  @override
  String get settingsQuickLanguages => 'Quick languages';

  @override
  String get settingsQuickLanguagesDetail =>
      'Languages shown in the floating button\'s long-press menu';

  @override
  String get quickLanguagesTitle => 'Edit quick languages';

  @override
  String quickLanguagesHint(int count, int max, int min) {
    return '$count/$max selected, at least $min. Tap to toggle.';
  }

  @override
  String get settingsSectionAuto => 'Auto translate';

  @override
  String get settingsAutoTranslate =>
      'Translate automatically when the screen changes';

  @override
  String get settingsAutoTranslateDetail =>
      'After a translation, lightly watches the screen and starts translating as soon as the text changes or scrolling stops. Unchanged text is skipped. Leaving it on uses more battery and may warm the device.';

  @override
  String get settingsAutoTranslateUnavailable =>
      'Only available when the capture area is full screen or a fixed area.';

  @override
  String get settingsAutoTranslateOverlayOnly =>
      'Only available when results are shown over the text (overlay).';

  @override
  String get settingsAutoTranslateTurnedOff =>
      'Auto translate was turned off for this display';

  @override
  String get settingsHideOverlayOnly => 'Over-text display only';

  @override
  String get settingsAutoShowDelay =>
      'Show the new translation (after you stop)';

  @override
  String get settingsHideAfterInteraction =>
      'Close the result after you touch the screen';

  @override
  String get settingsAutoInstant => 'Now';

  @override
  String get settingsAutoNever => 'Close manually';

  @override
  String secondsShort(String value) {
    return '${value}s';
  }

  @override
  String get settingsSectionEtc => 'More';

  @override
  String get settingsAbout => 'About';

  @override
  String get modelsTitle => 'Language models';

  @override
  String get modelsHeadline => 'On-device languages';

  @override
  String get modelsHighlight => 'On-device';

  @override
  String get modelsBody =>
      'About 30MB per language. Once downloaded, translation works offline.';

  @override
  String get modelsWifiOnly => 'Download on Wi-Fi only';

  @override
  String get modelsWifiOnlyDetail => 'Won\'t use mobile data';

  @override
  String get modelsInstalled => 'Installed';

  @override
  String get modelsNotInstalled => 'Not downloaded';

  @override
  String get modelsDownloading => 'Downloading';

  @override
  String get modelsDownloadFailed => 'Download failed. Check your connection';

  @override
  String modelsSize(int size) {
    return 'About ${size}MB';
  }

  @override
  String get modelsDownload => 'Download';

  @override
  String get modelsDelete => 'Delete';

  @override
  String get modelsCancel => 'Cancel';

  @override
  String get modelsSectionInstalled => 'Downloaded';

  @override
  String get modelsSectionAvailable => 'Available';

  @override
  String get modelsTargetOnly => 'Target only';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutPrivacy => 'Privacy policy';

  @override
  String get aboutLicenses => 'Open source licenses';

  @override
  String get aboutPending => 'Coming soon';

  @override
  String get vocabTitle => 'Vocabulary';

  @override
  String get vocabHomeHint => 'Browse the words you saved';

  @override
  String get vocabEmpty => 'No word lists yet';

  @override
  String get vocabEmptyHint => 'Create one to save words while you translate';

  @override
  String get vocabNewBook => 'New list';

  @override
  String get vocabNameHint => 'List name';

  @override
  String get vocabCreate => 'Create';

  @override
  String get vocabRename => 'Rename';

  @override
  String get vocabDelete => 'Delete';

  @override
  String get vocabCancel => 'Cancel';

  @override
  String get vocabSave => 'Save';

  @override
  String get vocabNameTaken => 'A list with this name already exists';

  @override
  String vocabWordCount(int count) {
    return 'Words: $count';
  }

  @override
  String vocabMemorizedCount(int count) {
    return '$count memorized';
  }

  @override
  String vocabDeleteBookTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get vocabDeleteBookBody =>
      'Only this wordbook goes away. Words that are also in other wordbooks stay; words found nowhere else are deleted too.';

  @override
  String get vocabSearchHint => 'Search words';

  @override
  String get vocabSortNewest => 'Newest';

  @override
  String get vocabSortOldest => 'Oldest';

  @override
  String get vocabSortAlphabetical => 'A–Z';

  @override
  String get vocabSortAccuracyHigh => 'Accuracy: high to low';

  @override
  String get vocabSortAccuracyLow => 'Accuracy: low to high';

  @override
  String get vocabSortLabel => 'Sort';

  @override
  String get vocabFilterLabel => 'Filter';

  @override
  String get vocabFilterAll => 'All';

  @override
  String get vocabFilterNotStudied => 'Not studied yet';

  @override
  String get vocabFilterLow => 'Under 50%';

  @override
  String get vocabFilterMid => '50-80%';

  @override
  String get vocabFilterHigh => '80% or more';

  @override
  String vocabAccuracy(int percent) {
    return '$percent% correct';
  }

  @override
  String vocabAccuracyDetail(int correct, int attempt) {
    return '$correct/$attempt';
  }

  @override
  String vocabBookAccuracy(int percent, int correct, int attempt) {
    return 'Overall $percent% correct ($correct/$attempt)';
  }

  @override
  String get vocabNoWords => 'This list is empty';

  @override
  String get vocabSearchBooks => 'Wordbooks';

  @override
  String get vocabSearchWords => 'Words';

  @override
  String get vocabNoResult => 'No matching words';

  @override
  String get vocabMove => 'Move to another list';

  @override
  String get vocabMoveTitle => 'Move to';

  @override
  String get vocabMoveNoOther => 'There is no other list to move to';

  @override
  String get vocabMemorizedLabel => 'Memorized';

  @override
  String get vocabWordDetailTitle => 'Word';

  @override
  String get vocabMeaning => 'Meaning';

  @override
  String get vocabPronunciation => 'Pronunciation';

  @override
  String get vocabPartOfSpeech => 'Part of speech';

  @override
  String get vocabContextMeaning => 'Meaning in context';

  @override
  String get vocabSentence => 'Example from the screen';

  @override
  String get vocabSourceApp => 'Source';

  @override
  String get vocabSavedAt => 'Saved on';

  @override
  String get vocabAddTo => 'Also add to another list';

  @override
  String get vocabAddToTitle => 'Add to';

  @override
  String get vocabAddedToast => 'Added to the list';

  @override
  String get vocabAddDuplicate => 'That list already has this word';

  @override
  String get vocabRemoveFromBook => 'Remove from wordbook';

  @override
  String get vocabRemoveFromBookTitle => 'Remove from this list?';

  @override
  String get vocabAddMeaning => 'Add meaning';

  @override
  String get vocabAddMeaningTitle => 'Add meaning';

  @override
  String get vocabEditMeaningTitle => 'Edit meaning';

  @override
  String get vocabSameWordTitle => 'This word is already saved';

  @override
  String get vocabSameWordAdd => 'Add meaning';

  @override
  String get vocabAlreadyInBook => 'This word is already in this list';

  @override
  String get vocabMeaningDuplicate => 'That meaning already exists';

  @override
  String get vocabMeaningLast => 'You can\'t delete the last meaning';

  @override
  String get vocabMeaningDeleteTitle => 'Delete this meaning?';

  @override
  String get vocabProgressByBook => 'Progress by list';

  @override
  String get vocabMemorizedShort => 'Memorized';

  @override
  String get vocabNotMemorizedShort => 'Learning';

  @override
  String vocabMeaningN(int n) {
    return 'Meaning $n';
  }

  @override
  String vocabSameWordMessage(String word, String meanings) {
    return 'Add a meaning to “$word”?\nExisting: $meanings';
  }

  @override
  String get vocabAllWords => 'All words';

  @override
  String vocabAllWordsCount(int count) {
    return '$count';
  }

  @override
  String vocabMoreMeanings(int count) {
    return '+$count more';
  }

  @override
  String vocabOverallAccuracy(int percent, int correct, int attempt) {
    return 'Overall accuracy $percent% ($correct/$attempt)';
  }

  @override
  String get vocabDeleteWord => 'Delete word';

  @override
  String get vocabDeleteWordTitle => 'Delete this word?';

  @override
  String get vocabWordGone => 'This word was already deleted';

  @override
  String get vocabAddWord => 'Add word';

  @override
  String get vocabAddToBook => 'Add to wordbook';

  @override
  String get vocabWordHint => 'Word';

  @override
  String get vocabMeaningHint => 'Meaning';

  @override
  String get vocabPronunciationHint => 'Pronunciation (optional)';

  @override
  String get vocabPartOfSpeechHint => 'Part of speech (optional)';

  @override
  String get vocabContextMeaningHint => 'Meaning in context (optional)';

  @override
  String get vocabSentenceHint => 'Example sentence (optional)';

  @override
  String get vocabOptPronunciation => 'Pronunciation';

  @override
  String get vocabOptPartOfSpeech => 'Part of speech';

  @override
  String get vocabOptContextMeaning => 'Context meaning';

  @override
  String get vocabOptSentence => 'Example';

  @override
  String get vocabOptRemove => 'Remove';

  @override
  String get vocabSaveTo => 'Save to';

  @override
  String vocabSavedTo(String name) {
    return 'Saved to ‘$name’';
  }

  @override
  String get vocabEditWord => 'Edit word';

  @override
  String get vocabEdited => 'Word updated';

  @override
  String get vocabEditFailed =>
      'Couldn\'t update. Check whether this word already exists in the wordbook';

  @override
  String get vocabSaveFailed => 'Could not save. Check the word and meaning';

  @override
  String get vocabHistoryAddTitle => 'Add a word from history';

  @override
  String get learnTitle => 'Study';

  @override
  String get learnPickBook => 'Word list to study';

  @override
  String get learnNoBooks => 'No word lists yet';

  @override
  String get learnNoBooksHint =>
      'Save words from a translation result or history and you can study them here';

  @override
  String get learnPickBookHint =>
      'Pick one or more word lists to study together.';

  @override
  String learnPickBookDone(int count) {
    return 'Done · $count selected';
  }

  @override
  String get learnBook => 'Word list';

  @override
  String learnBookStats(int count, int memorized) {
    return 'Words: $count · $memorized memorized';
  }

  @override
  String get learnTypes => 'Study type';

  @override
  String get learnTest => 'Test';

  @override
  String get learnTestHint => 'Choices · typing';

  @override
  String get learnTestNeedWords => 'Save at least one word to take it';

  @override
  String get learnCards => 'Cards';

  @override
  String get learnGames => 'Mini games';

  @override
  String get learnMatch => 'Matching';

  @override
  String get learnCardsHint => 'Flip to memorize';

  @override
  String get cardsTitle => 'Flashcards';

  @override
  String cardsProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String cardsUnknownCount(int count) {
    return 'Not yet $count';
  }

  @override
  String cardsKnownCount(int count) {
    return 'Known $count';
  }

  @override
  String get cardsFlipHint => 'Tap to flip';

  @override
  String get cardsSwipeHint => 'Swipe left if not yet, right if you know it';

  @override
  String get cardsKnown => 'Got it';

  @override
  String get cardsUnknown => 'Not yet';

  @override
  String get cardsResultTitle => 'Flashcard results';

  @override
  String cardsResultSummary(int known, int unknown) {
    return '$known known, $unknown to review';
  }

  @override
  String get cardsAllKnown => 'You know them all!';

  @override
  String get cardsReviewUnknown => 'Review only the ones I missed';

  @override
  String get cardsRestart => 'Start over';

  @override
  String get cardsDone => 'Done';

  @override
  String get cardsUnknownWords => 'Words to review';

  @override
  String get learnMatchHint => 'Draw lines';

  @override
  String get learnFall => 'Falling words';

  @override
  String get learnAssemble => 'Word assembly';

  @override
  String get matchTitle => 'Matching';

  @override
  String matchScore(int score) {
    return 'Score $score';
  }

  @override
  String matchRemaining(int count) {
    return '$count words left';
  }

  @override
  String get matchHint => 'Drag a word onto its meaning';

  @override
  String get matchResultTitle => 'Line match results';

  @override
  String get matchRetry => 'Play again';

  @override
  String get learnFallHint => 'Typing game';

  @override
  String get fallTitle => 'Falling words';

  @override
  String get fallRules =>
      'You lose a life when a block hits the bottom. 3 lives, and it speeds up';

  @override
  String get fallModeMeaning => 'Word → meaning';

  @override
  String get fallModeSpelling => 'Meaning → spelling';

  @override
  String get fallModeMeaningHint =>
      'Type the meaning of the falling word. For meanings split by commas, one is enough';

  @override
  String get fallModeSpellingHint =>
      'Type the word for the falling meaning. Case is ignored';

  @override
  String get fallInputMeaning => 'Type the meaning';

  @override
  String get fallInputSpelling => 'Type the word';

  @override
  String get fallResultTitle => 'Falling words results';

  @override
  String fallDestroyed(int count) {
    return '$count destroyed';
  }

  @override
  String get fallSend => 'Send';

  @override
  String get fallSpeed => 'Falling speed';

  @override
  String fallSpeedValue(String value) {
    return '${value}x';
  }

  @override
  String get fallSlow => 'Slower';

  @override
  String get fallFast => 'Faster';

  @override
  String fallCombo(int count) {
    return '$count combo';
  }

  @override
  String get fallMissedWords => 'Missed words';

  @override
  String get learnAssembleHint => 'Put pieces together';

  @override
  String get assembleTitle => 'Word assembly';

  @override
  String get assembleModePieces => 'Pick pieces';

  @override
  String get assembleModeLetters => 'Order letters';

  @override
  String get assembleModePiecesHint =>
      'Start from an empty slot and pick piece cards to build the word. Pieces of other words are mixed in as decoys';

  @override
  String get assembleModeLettersHint =>
      'Shuffled letters sit in one row. Drag letters to swap places until the word is right. No cards to pick';

  @override
  String get assembleSlot => 'Your word';

  @override
  String get assembleSlotHint => 'Drag cards in here';

  @override
  String get assembleCards => 'Cards';

  @override
  String get assembleSortTitle => 'Put the letters in order';

  @override
  String get assembleSortHint =>
      'Drag letters to swap places, or tap two letters in turn';

  @override
  String get assembleUndo => 'Undo';

  @override
  String get assembleDragHint =>
      'Drag cards in, or tap to fill. Drag a placed card to reorder';

  @override
  String get assembleResultTitle => 'Word assembly results';

  @override
  String get wotdSpeak => 'Listen';

  @override
  String get wotdTitle => 'Word of the day';

  @override
  String get wotdAnother => 'Another word';

  @override
  String get wotdReveal => 'Show meaning';

  @override
  String get learnComingSoon => 'Coming soon';

  @override
  String get testTitle => 'Word test';

  @override
  String get testStart => 'Start';

  @override
  String testQuestionCount(int count) {
    return 'Questions: $count';
  }

  @override
  String get testMode => 'Mode';

  @override
  String get testModeChoice => 'Multiple choice';

  @override
  String get testModeTyping => 'Type it';

  @override
  String get testModeChoiceHint =>
      'See a word and pick its meaning from 4 choices';

  @override
  String get testModeTypingHint =>
      'See a meaning and type the word. Case and surrounding spaces are ignored';

  @override
  String testChoiceUnavailable(int min) {
    return 'Multiple choice needs at least $min words across your word lists';
  }

  @override
  String get testCannotStart =>
      'Couldn’t make questions. Save more words first';

  @override
  String testProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String testCorrectSoFar(int count) {
    return 'Correct: $count';
  }

  @override
  String get testPromptMeaning => 'Type the matching word';

  @override
  String get testPromptWord => 'What does it mean?';

  @override
  String get testAnswerHint => 'Type the word';

  @override
  String get testSubmit => 'Check';

  @override
  String get testNext => 'Next';

  @override
  String get testSeeResult => 'See result';

  @override
  String get testCorrect => 'Correct!';

  @override
  String get testWrongTitle => 'Incorrect';

  @override
  String get testAnswerLabel => 'Answer';

  @override
  String testWrong(String answer) {
    return 'Answer: $answer';
  }

  @override
  String get testResultTitle => 'Test result';

  @override
  String testScore(int correct, int total) {
    return '$correct / $total';
  }

  @override
  String get testPerfect => 'You got them all!';

  @override
  String testWrongCount(int count) {
    return 'Missed words: $count';
  }

  @override
  String get testWrongWords => 'Missed words';

  @override
  String testYourAnswer(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String get testRetry => 'Try again';

  @override
  String get testRetryWrong => 'Retry wrong words';

  @override
  String get testDone => 'Done';

  @override
  String get vocabStudy => 'Study words';

  @override
  String get vocabStudyHint => 'Check what you know with a word test';

  @override
  String get engineGemma => 'Gemma (on-device AI)';

  @override
  String get engineGemmaDetail =>
      'AI translation on your phone · no key or internet · model download required';

  @override
  String get engineNeedsModel => 'Download the Gemma model first';

  @override
  String get settingsGemma => 'Gemma model';

  @override
  String get settingsGemmaDetail => 'Download or delete the on-device AI model';

  @override
  String get gemmaTitle => 'On-device AI';

  @override
  String get gemmaIntro =>
      'The Gemma AI model translates right on your phone, so the text is never sent over the internet and no API key is needed. You download the model once, and the phone may get slow or warm while translating.';

  @override
  String get gemmaModelName => 'Gemma 3 1B (int4)';

  @override
  String get gemmaStateReady => 'Downloaded · ready to use';

  @override
  String gemmaStateDownloading(int percent, int size) {
    return 'Downloading $percent% · about ${size}MB';
  }

  @override
  String gemmaStateNotDownloaded(int size) {
    return 'Not downloaded · about ${size}MB';
  }

  @override
  String get gemmaCancel => 'Cancel download';

  @override
  String get gemmaResume => 'Resume download';

  @override
  String get gemmaDeleteTitle => 'Delete the Gemma model?';

  @override
  String get gemmaDeleteBody =>
      'The model file is removed from this phone. You will need to download it again to use it.';

  @override
  String get gemmaUse => 'Translate with Gemma';

  @override
  String get gemmaUseDetail =>
      'When on, Gemma is tried first. If it fails, the other AI engine and then ML Kit take over';

  @override
  String gemmaRamLow(String device, String min) {
    return 'This phone\'s memory (${device}GB) is too low to run the model. At least ${min}GB is needed.';
  }

  @override
  String get gemmaTokenTitle => 'Hugging Face token';

  @override
  String get gemmaTokenIntro =>
      'The Gemma model can only be downloaded after you accept its terms. 1) Sign in to Hugging Face and accept the Gemma terms on the model page, 2) create a Read token and paste it below. The token is encrypted and stays on this phone.';

  @override
  String get gemmaTokenHint => 'Hugging Face token (hf_...)';

  @override
  String get gemmaTokenSavedHint =>
      'A token is saved · paste a new one to replace it';

  @override
  String get gemmaTokenSaved => 'Token saved';

  @override
  String get gemmaTokenRemove => 'Remove saved token';

  @override
  String get gemmaLicenseLink => 'Accept the terms on the model page';

  @override
  String get gemmaTokenLink => 'Create a token on Hugging Face';

  @override
  String get gemmaErrorToken =>
      'A Hugging Face token is needed to download the model. Paste and save one, then try again.';

  @override
  String get gemmaErrorLicense =>
      'Your token works, but you have not accepted the Gemma terms yet. Accept them on the model page, then try again.';

  @override
  String get gemmaErrorNetwork =>
      'Download failed. Check your connection, or connect to Wi-Fi if downloads are Wi-Fi only.';

  @override
  String get gemmaErrorSpace =>
      'Not enough storage. Free some space and try again.';

  @override
  String get gemmaErrorUnknown =>
      'Could not download the model. Please try again later.';

  @override
  String get gemmaFootnote =>
      'The model stays on this device and translates offline. The Gemma Terms of Use apply.';

  @override
  String get navVocabulary => 'Words';

  @override
  String get navHistory => 'History';

  @override
  String get homeSectionStudy => 'Study';

  @override
  String homeStudySummary(int books, int words) {
    return '$books wordbooks · $words words';
  }

  @override
  String get homeStudyEmpty =>
      'Save words from translations to study them here';

  @override
  String get homeStudyStart => 'Start studying';

  @override
  String get settingsSectionTheme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get homeStudyRecord => 'Study record';

  @override
  String get homeStatMemorized => 'Words memorized';

  @override
  String get homeStreakUnit => 'day streak';

  @override
  String get homeStreakStart => 'Study today to start your streak';

  @override
  String get homeStreakKeep => 'Study today to keep your streak';

  @override
  String get homeStreakDone => 'Done for today!';

  @override
  String homeStreakBest(int days) {
    return 'Best $days days';
  }

  @override
  String homeMemorizedOf(int words) {
    return 'of $words words';
  }

  @override
  String get homeRankTitle => 'My wordbook ranking';

  @override
  String homeRankCount(int count) {
    return '$count';
  }

  @override
  String get navTranslate => 'Translate';

  @override
  String get navTranslateRun => 'Start translating';

  @override
  String get navTranslateSettings => 'Translation settings';

  @override
  String get navTranslateStop => 'Stop';

  @override
  String get homeLearnModes => 'Cards · tests · games';

  @override
  String get homeCaptureMode => 'Capture mode';

  @override
  String get homeLanguagesTile => 'Languages · models';

  @override
  String get homeToday => 'Today';

  @override
  String homeMemorizedRatio(int memorized, int words) {
    return 'Memorized $memorized / $words';
  }

  @override
  String homeTopBook(String name) {
    return 'Top wordbook · $name';
  }

  @override
  String get vocabMyBooks => 'My wordbooks';

  @override
  String get vocabMenu => 'Wordbook menu';

  @override
  String get vocabTakeTest => 'Take a test';

  @override
  String vocabWordsBand(int count) {
    return 'Words $count';
  }

  @override
  String learnStartWith(String mode) {
    return 'Start $mode';
  }

  @override
  String get recordStudy => 'Study record';

  @override
  String recordTodayRatio(int percent) {
    return '$percent% of today\'s goals';
  }

  @override
  String get recordLegend => 'Filled by how much of the goals you reached';

  @override
  String get recordTranslations => 'Translations';

  @override
  String get recordPrevMonth => 'Previous month';

  @override
  String get recordNextMonth => 'Next month';

  @override
  String get recordPickMonth => 'Pick month';

  @override
  String get recordPrevYear => 'Previous year';

  @override
  String get recordNextYear => 'Next year';

  @override
  String goalDayTitle(String date) {
    return 'Goals for $date';
  }

  @override
  String goalDoneCount(int done, int total) {
    return '$done/$total done';
  }

  @override
  String get goalSettings => 'Goal settings';

  @override
  String get goalSettingsTitle => 'Study goals';

  @override
  String get goalMemorized => 'Words memorized';

  @override
  String get goalMinutes => 'Study time';

  @override
  String get goalSessions => 'Study sessions';

  @override
  String get goalMemorizedHint => 'Counted when you mark a word as memorized';

  @override
  String get goalMinutesHint => 'Time spent in the app';

  @override
  String get goalSessionsHint => 'Finished cards, tests and games';

  @override
  String goalValueWords(int value, int target) {
    return '$value / $target words';
  }

  @override
  String goalValueMinutes(int value, int target) {
    return '$value / $target min';
  }

  @override
  String goalValueSessions(int value, int target) {
    return '$value / $target';
  }

  @override
  String goalTargetWords(int n) {
    return '$n words';
  }

  @override
  String goalTargetMinutes(int n) {
    return '$n min';
  }

  @override
  String goalTargetSessions(int n) {
    return '$n times';
  }

  @override
  String goalRatio(int percent) {
    return '$percent% done';
  }

  @override
  String get goalDone => 'Done';

  @override
  String get goalDaily => 'Daily';

  @override
  String get goalOnlyThisDay => 'This day';

  @override
  String get goalAddForDay => 'Add a goal for this day';

  @override
  String get goalAddDaily => 'Add a daily goal';

  @override
  String get goalAutoSection => 'Daily goals · counted automatically';

  @override
  String get goalCustomSection => 'Daily goals · check yourself';

  @override
  String get goalSettingsNote =>
      'Changes to daily goals apply from today; past records stay. Days with a dot have their own goals.';

  @override
  String get goalNone => 'No goals yet. Set them in goal settings.';

  @override
  String get goalTitleHint => 'e.g. Memorize 15 words';

  @override
  String get goalTargetHintWords => 'Set how many words to memorize per day.';

  @override
  String get goalTargetHintTime =>
      'Set how many minutes to use the app per day.';

  @override
  String get goalTargetHintCount =>
      'Set how many cards, tests or games to finish per day.';

  @override
  String get goalHourUnit => 'h';

  @override
  String get goalMinuteUnit => 'min';

  @override
  String get goalTimeWheelHint => 'Spin hours and minutes · minutes step by 5';

  @override
  String get goalTargetHint => 'Choose how much counts as done each day.';

  @override
  String get goalRemove => 'Remove goal';

  @override
  String homeGoalToday(int done, int total) {
    return '$done / $total done today';
  }

  @override
  String get homeGoalNone => 'Set a goal';

  @override
  String get homeWrongWords => 'Words to review';

  @override
  String get homeReview => 'Review';

  @override
  String homeWrongCount(int n) {
    return 'Missed $n';
  }

  @override
  String get vocabColor => 'Change color';

  @override
  String get wordbookEditTitle => 'Edit wordbook';

  @override
  String get wordbookFieldName => 'Name';

  @override
  String get wordbookFieldColor => 'Color';

  @override
  String get wordbookFieldIcon => 'Icon';

  @override
  String get wordbookSectionTag => 'Tags';

  @override
  String get wordbookTagLanguage => 'Language';

  @override
  String get wordbookTagLanguageHint =>
      'Used to filter the wordbook list by language';

  @override
  String get wordbookTagNone => 'Not set';

  @override
  String get vocabMenuEdit => 'Edit wordbook';

  @override
  String get vocabMenuSort => 'Sort words';

  @override
  String get vocabMenuView => 'View mode';

  @override
  String get vocabMenuDeleteBook => 'Delete wordbook';

  @override
  String get vocabViewBoth => 'Word and meaning';

  @override
  String get vocabViewWordOnly => 'Word only';

  @override
  String get vocabViewMeaningOnly => 'Meaning only';

  @override
  String get vocabViewHint =>
      'Applies to every word list. Tap the hidden side to reveal it.';

  @override
  String get vocabSortSheetTitle => 'Sort words';

  @override
  String get vocabActionDetail => 'View word details';

  @override
  String get vocabActionMemorize => 'Mark as memorized';

  @override
  String get vocabActionUnmemorize => 'Unmark memorized';

  @override
  String get settingsSectionTranslate => 'Translation';

  @override
  String get translateSettingsTitle => 'Translation settings';

  @override
  String get translateSettingsHint =>
      'Engine · capture · display · auto translate';

  @override
  String get learnRange => 'Range';

  @override
  String get learnRangeAll => 'All';

  @override
  String get learnRangePart => 'Part';

  @override
  String learnRangeOf(int total, int n) {
    return '$n of $total words';
  }

  @override
  String learnRangeCount(int n) {
    return '$n';
  }

  @override
  String get learnWrongBook => 'Wrong answers';

  @override
  String get learnWrongBookHint =>
      'Only words you got wrong · drops out once memorized';

  @override
  String get learnMakeWord => 'Make a word';

  @override
  String get learnMakeWordHint => 'Add a new word';

  @override
  String get settingsSheetConfirm => 'OK';

  @override
  String get captureHintFull => 'Translate the whole screen at once';

  @override
  String get captureHintRegion => 'Drag to pick the area to translate';

  @override
  String get captureHintFixed => 'Translate only the saved area';

  @override
  String get displayHintList => 'Show original and translation per block';

  @override
  String get displayHintParagraph => 'Show as one continuous paragraph';

  @override
  String get displayHintOverlay =>
      'Cover the on-screen text with the translation';

  @override
  String get onboardingIntro4Title => 'Memorize steadily with cards and games';

  @override
  String get onboardingIntro4Highlight => 'steadily';

  @override
  String get onboardingIntro4Body =>
      'Memorize with cards, tests and games, hit your goals and keep a daily streak.';

  @override
  String get onboardingGoalTitle => 'Set a daily study goal';

  @override
  String get onboardingGoalHighlight => 'study goal';

  @override
  String get onboardingGoalBody =>
      'Turn on goals that count automatically. You can add goals to check off yourself later.';

  @override
  String get onboardingGoalAuto => 'Auto-counted · Recommended';

  @override
  String get onboardingGoalManual => 'Check yourself · Recommended';

  @override
  String get onboardingGoalSample => 'Read 5 example sentences';

  @override
  String get onboardingGoalLater => 'Maybe later';

  @override
  String get adLabel => 'Ad';

  @override
  String adBanner(String size) {
    return 'Banner ad · $size';
  }

  @override
  String homeWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get homeWeekPick => 'Pick a week';

  @override
  String get homeWeekPrev => 'Previous week';

  @override
  String get homeWeekNext => 'Next week';

  @override
  String get homeWrongEmpty => 'No missed words yet';

  @override
  String adLargeBanner(String size) {
    return 'Large banner · $size';
  }

  @override
  String vocabWordsShort(int count) {
    return '$count words';
  }

  @override
  String get vocabBuiltIn => 'Built-in';

  @override
  String get vocabBuiltInEmpty => 'No built-in wordbooks yet';

  @override
  String get vocabBuiltInEmptyHint => 'They will show up here when ready';

  @override
  String get vocabSeeAll => 'See all';

  @override
  String vocabBuiltInMemorized(int memorized, int words) {
    return 'Memorized $memorized / $words';
  }

  @override
  String get vocabNoSample => 'No words yet';

  @override
  String get vocabGroupByBook => 'By wordbook';

  @override
  String get vocabMineRecent => 'Recently studied';

  @override
  String get vocabMineName => 'By name';

  @override
  String get vocabMineCount => 'Most words';

  @override
  String get searchHint => 'Search words and wordbooks';

  @override
  String searchLanguages(int count) {
    return 'Languages · $count by popularity';
  }

  @override
  String get searchAll => 'All';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchClearAll => 'Clear all';

  @override
  String get searchRecentEmpty => 'No recent searches';

  @override
  String searchBooksBand(int count) {
    return 'Wordbooks $count';
  }

  @override
  String searchWordsBand(int count) {
    return 'Words $count';
  }

  @override
  String get searchRemove => 'Remove';

  @override
  String get vocabModeWordOnly => 'Words only';

  @override
  String get vocabModeMeaningOnly => 'Meanings only';

  @override
  String get sourceAuto => 'Auto detect';

  @override
  String get pairSource => 'From';

  @override
  String get pairTarget => 'To';

  @override
  String get pairSwap => 'Swap languages';

  @override
  String get seeDetail => 'Details';

  @override
  String settingsGoalCount(int count) {
    return '$count goals';
  }

  @override
  String get settingsWordAlarm => 'Word of the day reminder';

  @override
  String get settingsWordView => 'Word display';

  @override
  String get settingsSectionData => 'Data';

  @override
  String get settingsSaveHistory => 'Save history';

  @override
  String get cacheTitle => 'Cache';

  @override
  String get cacheHeadline => 'Translation cache';

  @override
  String get cacheBody => 'Saves time when the same text is translated again.';

  @override
  String get cacheUsage => 'Usage';

  @override
  String get cacheCurrent => 'Current size';

  @override
  String get cacheLimit => 'Size limit';

  @override
  String get cacheAuto => 'Auto cleanup';

  @override
  String get cacheAutoTrim => 'Delete oldest when over the limit';

  @override
  String get cacheClear => 'Clear cache';

  @override
  String get cacheCleared => 'Cache cleared';

  @override
  String get backupTitle => 'Backup & restore';

  @override
  String get backupSection => 'Backup';

  @override
  String get backupExport => 'Export to file';

  @override
  String get backupExportHint => 'Wordbooks · study records · settings';

  @override
  String get backupImport => 'Import from file';

  @override
  String get backupImportHint => 'Restore from an exported file';

  @override
  String get backupKeyNote => 'API keys are not included in backups.';

  @override
  String get notReady => 'Not available yet';

  @override
  String get aboutTagline => 'Translate the text on your screen.';

  @override
  String get aboutSectionLegal => 'Terms & licenses';

  @override
  String get aboutTerms => 'Terms of service';

  @override
  String get aboutGemmaTerms => 'Gemma terms of use';

  @override
  String quickLanguagesNote(int max) {
    return 'Shown first in the floating button menu and the language menus. Add from downloaded languages, up to $max.';
  }

  @override
  String get quickRemove => 'Remove';

  @override
  String get quickAdd => 'Add language';

  @override
  String get quickAddTitle => 'Add quick languages';

  @override
  String get quickAddHint =>
      'Choose from downloaded languages. To use another language, download it first.';

  @override
  String get quickAddEmpty =>
      'No downloaded languages to add. Download one first.';

  @override
  String quickAddConfirm(int count) {
    return 'Add $count';
  }

  @override
  String countItems(int count) {
    return '$count';
  }

  @override
  String get modelsBase => 'Default';

  @override
  String get modelsBaseLanguage => 'Default language';

  @override
  String modelsSizeShort(int size) {
    return '${size}MB';
  }

  @override
  String modelsTotal(int size) {
    return 'Downloaded languages: ${size}MB';
  }

  @override
  String get modelsDownloadFailedShort => 'Download failed';

  @override
  String get enginePickTitle => 'Engine';

  @override
  String get enginePickHint =>
      'Engines are tried from the top; if one fails the next takes over. Drag to reorder, and turn off any AI you don’t want.';

  @override
  String get enginePriority => 'Priority';

  @override
  String get engineAlways => 'Always on';

  @override
  String get engineMlKitShort => 'Default · free · offline';

  @override
  String get engineInUse => 'In use';

  @override
  String get engineReady => 'Ready';

  @override
  String get engineOff => 'Off';

  @override
  String get engineNotDownloaded => 'Not downloaded';

  @override
  String get engineKeyNeeded => 'Key needed';

  @override
  String get enginePrivateAi => 'Translation AI';

  @override
  String get enginePrivateAiHint => 'Fast on-device translation';

  @override
  String get externalKeysTitle => 'External AI keys';

  @override
  String get externalKeysHint => 'Gemini · Groq · age check';

  @override
  String get vocabViewBothShort => 'Word + meaning';

  @override
  String get vocabViewBothHint => 'Show both in one row';

  @override
  String get vocabViewWordOnlyHint => 'Meaning is hidden. Tap to check';

  @override
  String get vocabViewMeaningOnlyHint => 'Word is hidden. Tap to check';

  @override
  String get vocabSortSheetHint =>
      'Applies to every word list. Accuracy comes from tests and games; unsolved words go last.';

  @override
  String vocabMeaningsBand(int count) {
    return 'Meanings $count';
  }

  @override
  String get vocabStudyingShort => 'Learning';

  @override
  String vocabProgressSolved(String status, int attempt, int correct) {
    return '$status · $correct of $attempt correct';
  }

  @override
  String vocabProgressUnsolved(String status) {
    return '$status · Not tested yet';
  }

  @override
  String vocabSourceFrom(String app) {
    return 'Translated · $app';
  }

  @override
  String get vocabAddBook => 'Add to wordbook';

  @override
  String get vocabKeepOneBook => 'A word must stay in at least one wordbook';

  @override
  String get aiAgeBand => 'Age check';

  @override
  String get aiAgeRow => 'I\'m 18 or older';

  @override
  String get aiAgeRowSub => 'Required by the Gemini · Groq terms';

  @override
  String get apiKeyRow => 'API key';

  @override
  String get apiKeyNone => 'Not set';

  @override
  String get apiKeySet => 'Saved';

  @override
  String get apiKeyFootnote =>
      'Keys are encrypted and stored only on this device. They are never sent to our servers.';

  @override
  String get aiAgeNeeded => 'Turn on the age check first';

  @override
  String get aiAdvancedBand => 'More';

  @override
  String get aiAdvancedRow => 'Advanced';

  @override
  String get aiAdvancedRowSub => 'Tone · glossary · key PIN';

  @override
  String apiKeySheetTitle(String brand) {
    return '$brand API key';
  }

  @override
  String get apiKeySheetHintGemini =>
      'Paste a key from Google AI Studio. Text to translate is sent to Google.';

  @override
  String get apiKeySheetHintGroq =>
      'Paste a key from the Groq Console. Text to translate is sent to Groq.';

  @override
  String get apiKeyDelete => 'Delete key';

  @override
  String apiKeyDeleteTitle(String brand) {
    return 'Delete the $brand API key?';
  }

  @override
  String apiKeyDeleteBody(String brand) {
    return 'The key stored on this device is erased. Enter it again to use $brand.';
  }

  @override
  String get apiKeySavedTested => 'Key saved and verified';

  @override
  String apiKeySavedUntested(String reason) {
    return 'Key saved, but the check failed: $reason';
  }

  @override
  String get gemmaHeading => 'ScreEn Translation AI';

  @override
  String get gemmaTagline => 'An on-device model tuned for game and UI text.';

  @override
  String get gemmaBadgeNone => 'Not downloaded';

  @override
  String get gemmaBadgeLoading => 'Downloading';

  @override
  String get gemmaBadgeReady => 'Ready';

  @override
  String get gemmaBadgeInUse => 'In use';

  @override
  String get gemmaDeviceBand => 'This device';

  @override
  String get gemmaRecommended => 'Recommended model';

  @override
  String gemmaRamBasis(String gb) {
    return 'Based on ${gb}GB RAM';
  }

  @override
  String get gemmaTierStandard => 'Standard';

  @override
  String get gemmaTierUnsupported => 'Not enough RAM';

  @override
  String get gemmaSizeRow => 'Model size';

  @override
  String gemmaAbout(String size) {
    return 'About $size';
  }

  @override
  String get gemmaFreeRow => 'Free storage';

  @override
  String get gemmaDownloadBand => 'Download';

  @override
  String get gemmaWifiOnly => 'Download on Wi-Fi only';

  @override
  String gemmaDownloadButton(String size) {
    return 'Download model · about $size';
  }

  @override
  String get gemmaProgressRow => 'Downloading model';

  @override
  String get gemmaModelBand => 'Model';

  @override
  String get gemmaVersionRow => 'Version';

  @override
  String get gemmaVersionValue => 'Gemma 3 1B · Standard';

  @override
  String get gemmaUsedRow => 'Space used';

  @override
  String get gemmaUpdateRow => 'Check for updates';

  @override
  String get gemmaUpToDate => 'Up to date';

  @override
  String get gemmaManageBand => 'Manage';

  @override
  String get gemmaDeleteRow => 'Delete model';

  @override
  String get gemmaDeleteRowSub => 'You can download it again later';

  @override
  String get learnStartTitle => 'Start studying';

  @override
  String get learnBooksHeader => 'Wordbooks';

  @override
  String learnBooksSummary(int books, int words) {
    return '· $books books · $words words';
  }

  @override
  String get learnChange => 'Change';

  @override
  String get learnPickSheetTitle => 'Choose wordbooks';

  @override
  String get learnSelectAll => 'Select all';

  @override
  String get learnAuto => 'Auto';

  @override
  String get learnWordsUnit => 'words';

  @override
  String get resultTitle => 'Results';

  @override
  String get resultPerfect => 'Perfect!';

  @override
  String get resultGood => 'Well done!';

  @override
  String get resultKeepGoing => 'Give it another go';

  @override
  String resultStreak(int days) {
    return 'Day $days in a row';
  }

  @override
  String resultCorrect(int count) {
    return 'Correct $count';
  }

  @override
  String resultWrong(int count) {
    return 'Missed $count';
  }

  @override
  String get resultMemorizeAll => 'Mark all memorized';

  @override
  String get resultMemorized => 'Memorized';

  @override
  String get cardsFlipBackHint => 'Tap to flip back';

  @override
  String get cardsKnownLabel => 'Memorized';

  @override
  String get cardsSpeak => 'Play pronunciation';

  @override
  String get testCorrectLabel => 'Correct';

  @override
  String get testPickAnswer => 'Pick the answer';

  @override
  String testChoiceCorrect(String text) {
    return '$text · Correct';
  }

  @override
  String testLetterHint(int count, String first) {
    return '$count letters · starts with $first';
  }

  @override
  String get testSkip => 'I don\'t know';

  @override
  String get gameMatchBand => 'Drag from word to meaning';

  @override
  String get gameRemaining => 'Left';

  @override
  String get gameScoreLabel => 'Score';

  @override
  String get gameFloor => 'Floor';

  @override
  String get assemblePrompt => 'Complete the word';

  @override
  String get assemblePick => 'Pick pieces';

  @override
  String get assembleTrap => 'Some pieces are traps';

  @override
  String goalRemainWords(int n) {
    return '$n words left';
  }

  @override
  String goalRemainMinutes(int n) {
    return '$n min left';
  }

  @override
  String goalRemainSessions(int n) {
    return '$n left';
  }

  @override
  String goalDayOnlyTitle(String date) {
    return '$date · this day only';
  }

  @override
  String get goalAddTitle => 'Add goal';

  @override
  String get goalAddHintDaily => 'Write what you want to do each day.';

  @override
  String get goalAddHintDay => 'Write what you want to do on this day.';

  @override
  String get goalAdd => 'Add';

  @override
  String recordTotal(int n) {
    return '$n total';
  }

  @override
  String get historyPauseSave => 'Pause saving history';

  @override
  String get historyResumeSave => 'Resume saving history';

  @override
  String get historyClearTitle => 'Delete all translation history?';

  @override
  String get historyClearBody => 'This cannot be undone.';

  @override
  String historyDayToday(String date) {
    return 'Today · $date';
  }

  @override
  String historyDayYesterday(String date) {
    return 'Yesterday · $date';
  }

  @override
  String get goalMemorizedToday => 'Words memorized today';

  @override
  String get onboardingArtLangs => 'English → Korean';

  @override
  String get onboardingArtTranslated => 'Where is the nearest station?';

  @override
  String get onboardingArtDrag => 'Drag';

  @override
  String get onboardingArtFull => 'Full screen';

  @override
  String get onboardingArtWordHint => 'verb';

  @override
  String get onboardingSessionsHint => 'Cards, tests and games finished';

  @override
  String get onboardingMemorizedHint => 'Counted when marked memorized';

  @override
  String get onboardingLanguageSection => 'Translate into';

  @override
  String get permissionCaptureTitle => 'Screen capture';

  @override
  String get permissionCaptureBody => 'Android asks each time you translate';

  @override
  String get permissionCaptureAction => 'Info';

  @override
  String get permissionNote =>
      'You allow screen capture in the Android dialog when translation starts. Accessibility permission is not used.';

  @override
  String get onboardingSource => 'From';

  @override
  String get onboardingTarget => 'To';

  @override
  String get captureModeRegionLong => 'Drag to select';

  @override
  String secondsAfter(String value) {
    return 'After ${value}s';
  }

  @override
  String secondsLater(String value) {
    return 'After ${value}s';
  }

  @override
  String get settingsShowDelayInstantHint => 'As soon as the screen changes';

  @override
  String settingsShowDelayHint(String value) {
    return '${value}s after you stop';
  }

  @override
  String get settingsCloseManualHint => 'Blocks the screen until you close it';

  @override
  String get homeWeekPickHint => 'Tap a date to show that week';

  @override
  String get vocabAddSentence => 'Add example';

  @override
  String get vocabRemoveSentence => 'Remove example';

  @override
  String get contactTitle => 'Contact us';

  @override
  String get contactType => 'Topic';

  @override
  String get contactTypeBug => 'Bug';

  @override
  String get contactTypeQuality => 'Translation';

  @override
  String get contactTypeIdea => 'Idea';

  @override
  String get contactTypeOther => 'Other';

  @override
  String get contactMessage => 'Message';

  @override
  String get contactHint => 'Tell us what went wrong.';

  @override
  String get contactAttachBand => 'Attachments';

  @override
  String get contactDeviceInfo => 'Device info';

  @override
  String get contactDeviceInfoSub => 'App version · Android version · model';

  @override
  String get contactShots => 'Screenshots';

  @override
  String get contactShotsAdd => 'Add';

  @override
  String get contactShotsRemove => 'Remove screenshots';

  @override
  String get contactSendHint =>
      'Your mail app opens. Press send there to deliver it.';

  @override
  String get contactSend => 'Send by email';

  @override
  String get contactNoMailApp => 'No mail app found.';

  @override
  String get contactReplyTo => 'Reply email (optional)';

  @override
  String get contactReplyToHint => 'name@example.com';

  @override
  String get contactReplyToInvalid => 'Check the email address.';

  @override
  String get contactSendOnline => 'Send';

  @override
  String get contactSendOnlineHint =>
      'Sent from the app. If that fails, your mail app opens.';

  @override
  String get contactSending => 'Sending…';

  @override
  String get contactSent => 'Inquiry sent.';

  @override
  String get contactFailedOpenedMail => 'Sending failed. Opened your mail app.';

  @override
  String get contactLimited => 'You reached today\'s limit.';

  @override
  String get contactOpenMail => 'Mail app';

  @override
  String get contactPrivacy =>
      'Send delivers your text, attached images, reply email and device info (if on) to the developer through a Google Apps Script server, and they are kept in the developer’s mailbox. Check your images for personal information.';

  @override
  String get contactCopyAddress => 'Copy address';

  @override
  String get contactAddressCopied => 'Address copied.';

  @override
  String contactShotsSub(int max) {
    return 'Optional · up to $max';
  }

  @override
  String contactShotsCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String contactCount(int count, int max) {
    return '$count / $max';
  }
}
