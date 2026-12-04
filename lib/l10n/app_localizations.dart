import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
  ];

  /// Temporary app name until the final name is decided
  ///
  /// In en, this message translates to:
  /// **'Screen Translate'**
  String get appTitle;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get commonOpenSettings;

  /// No description provided for @commonAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get commonAllowed;

  /// No description provided for @commonNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonNotAllowed;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @onboardingIntro1Title.
  ///
  /// In en, this message translates to:
  /// **'Translate what\'s on screen instantly'**
  String get onboardingIntro1Title;

  /// No description provided for @onboardingIntro1Highlight.
  ///
  /// In en, this message translates to:
  /// **'instantly'**
  String get onboardingIntro1Highlight;

  /// No description provided for @onboardingIntro1Body.
  ///
  /// In en, this message translates to:
  /// **'Pick an area over any app and see the translation right there.'**
  String get onboardingIntro1Body;

  /// No description provided for @onboardingIntro2Title.
  ///
  /// In en, this message translates to:
  /// **'Pick just the part to translate'**
  String get onboardingIntro2Title;

  /// No description provided for @onboardingIntro2Highlight.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get onboardingIntro2Highlight;

  /// No description provided for @onboardingIntro2Body.
  ///
  /// In en, this message translates to:
  /// **'Drag to choose an area, or translate the whole screen at once.'**
  String get onboardingIntro2Body;

  /// No description provided for @onboardingIntro3Title.
  ///
  /// In en, this message translates to:
  /// **'Save unknown words to a wordbook'**
  String get onboardingIntro3Title;

  /// No description provided for @onboardingIntro3Highlight.
  ///
  /// In en, this message translates to:
  /// **'wordbook'**
  String get onboardingIntro3Highlight;

  /// No description provided for @onboardingIntro3Body.
  ///
  /// In en, this message translates to:
  /// **'Save translated words with their meanings and examples.'**
  String get onboardingIntro3Body;

  /// No description provided for @onboardingLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Which language should we translate into?'**
  String get onboardingLanguageTitle;

  /// No description provided for @onboardingLanguageHighlight.
  ///
  /// In en, this message translates to:
  /// **'translate'**
  String get onboardingLanguageHighlight;

  /// No description provided for @onboardingLanguageBody.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get onboardingLanguageBody;

  /// No description provided for @languageSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get languageSearchHint;

  /// No description provided for @languageOcrUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read as source'**
  String get languageOcrUnsupported;

  /// No description provided for @languageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching language'**
  String get languageEmpty;

  /// No description provided for @languagePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Target language'**
  String get languagePickerTitle;

  /// No description provided for @permissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions\nfor translation'**
  String get permissionTitle;

  /// No description provided for @permissionHighlight.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionHighlight;

  /// No description provided for @permissionBody.
  ///
  /// In en, this message translates to:
  /// **'Used only while translating. Screen content never leaves your device.'**
  String get permissionBody;

  /// No description provided for @permissionOverlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Display over other apps'**
  String get permissionOverlayTitle;

  /// No description provided for @permissionOverlayBody.
  ///
  /// In en, this message translates to:
  /// **'Shows results over other apps (required)'**
  String get permissionOverlayBody;

  /// No description provided for @permissionNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionNotificationTitle;

  /// No description provided for @permissionNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Tells you the translation service is running'**
  String get permissionNotificationBody;

  /// No description provided for @permissionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get permissionAllow;

  /// No description provided for @permissionContinue.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get permissionContinue;

  /// No description provided for @permissionPending.
  ///
  /// In en, this message translates to:
  /// **'Allow display over other apps to continue'**
  String get permissionPending;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get homeGreeting;

  /// Home title. homeHeadlineHighlight inside it is shown in the primary color.
  ///
  /// In en, this message translates to:
  /// **'Translate any screen'**
  String get homeHeadline;

  /// No description provided for @homeHeadlineHighlight.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get homeHeadlineHighlight;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettings;

  /// No description provided for @homeServiceStopped.
  ///
  /// In en, this message translates to:
  /// **'Translation service is off'**
  String get homeServiceStopped;

  /// No description provided for @homeServiceRunning.
  ///
  /// In en, this message translates to:
  /// **'Translation service is on'**
  String get homeServiceRunning;

  /// No description provided for @homeServiceHint.
  ///
  /// In en, this message translates to:
  /// **'When started, a translate button floats over other apps'**
  String get homeServiceHint;

  /// No description provided for @homeServiceRunningHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the translate button in any app'**
  String get homeServiceRunningHint;

  /// No description provided for @homeStart.
  ///
  /// In en, this message translates to:
  /// **'Start translating'**
  String get homeStart;

  /// No description provided for @homeStop.
  ///
  /// In en, this message translates to:
  /// **'Stop translating'**
  String get homeStop;

  /// No description provided for @homeStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get homeStatusOff;

  /// No description provided for @homeStatusOn.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get homeStatusOn;

  /// No description provided for @homeStarting.
  ///
  /// In en, this message translates to:
  /// **'Reopen consent prompt'**
  String get homeStarting;

  /// No description provided for @homeStatusStarting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get homeStatusStarting;

  /// No description provided for @homeStatusError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get homeStatusError;

  /// No description provided for @homeServiceStartingHint.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Start now\" on the screen capture prompt'**
  String get homeServiceStartingHint;

  /// No description provided for @homeServiceErrorHint.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start. Please try again'**
  String get homeServiceErrorHint;

  /// No description provided for @homePermissionsNeeded.
  ///
  /// In en, this message translates to:
  /// **'Allow permissions to start'**
  String get homePermissionsNeeded;

  /// No description provided for @homeSourceAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect'**
  String get homeSourceAuto;

  /// No description provided for @homeSectionSetup.
  ///
  /// In en, this message translates to:
  /// **'Translation setup'**
  String get homeSectionSetup;

  /// No description provided for @homeTargetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Target language'**
  String get homeTargetLanguage;

  /// No description provided for @homeModels.
  ///
  /// In en, this message translates to:
  /// **'Language models'**
  String get homeModels;

  /// No description provided for @homeModelsReady.
  ///
  /// In en, this message translates to:
  /// **'{count} ready'**
  String homeModelsReady(int count);

  /// No description provided for @homeModelsDownloading.
  ///
  /// In en, this message translates to:
  /// **'{count} downloading'**
  String homeModelsDownloading(int count);

  /// No description provided for @homeEngine.
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get homeEngine;

  /// No description provided for @homeAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press the floating button to change the capture area'**
  String get homeAreaHint;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get navLanguages;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @languagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languagesTitle;

  /// No description provided for @languagesSectionTarget.
  ///
  /// In en, this message translates to:
  /// **'Translate into'**
  String get languagesSectionTarget;

  /// No description provided for @languagesSectionDownload.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get languagesSectionDownload;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get homeRecent;

  /// No description provided for @homeRecentSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeRecentSeeAll;

  /// No description provided for @homeRecentFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get homeRecentFilterAll;

  /// No description provided for @homeRecentFilterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeRecentFilterToday;

  /// No description provided for @homeRecentFilterWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get homeRecentFilterWeek;

  /// No description provided for @homeRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No translations yet'**
  String get homeRecentEmpty;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search original or translation'**
  String get historySearchHint;

  /// No description provided for @historyNoResult.
  ///
  /// In en, this message translates to:
  /// **'No matching translations'**
  String get historyNoResult;

  /// No description provided for @historyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get historyDelete;

  /// No description provided for @historyClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get historyClearAll;

  /// No description provided for @historyClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all?'**
  String get historyClearConfirm;

  /// No description provided for @historyDetailTranslated.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get historyDetailTranslated;

  /// No description provided for @historyDetailOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get historyDetailOriginal;

  /// No description provided for @historyCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get historyCopy;

  /// No description provided for @historyCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get historyCopied;

  /// No description provided for @captureModeFull.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get captureModeFull;

  /// No description provided for @captureModeRegion.
  ///
  /// In en, this message translates to:
  /// **'Select area'**
  String get captureModeRegion;

  /// No description provided for @captureModeFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed area'**
  String get captureModeFixed;

  /// No description provided for @engineMlKit.
  ///
  /// In en, this message translates to:
  /// **'On-device'**
  String get engineMlKit;

  /// No description provided for @engineMlKitDetail.
  ///
  /// In en, this message translates to:
  /// **'ML Kit · offline · free'**
  String get engineMlKitDetail;

  /// No description provided for @engineGemini.
  ///
  /// In en, this message translates to:
  /// **'My Gemini key'**
  String get engineGemini;

  /// No description provided for @engineGeminiDetail.
  ///
  /// In en, this message translates to:
  /// **'More natural AI translation · API key needed'**
  String get engineGeminiDetail;

  /// No description provided for @engineGroq.
  ///
  /// In en, this message translates to:
  /// **'My Groq key'**
  String get engineGroq;

  /// No description provided for @engineGroqDetail.
  ///
  /// In en, this message translates to:
  /// **'Fast AI translation (Llama) · API key needed'**
  String get engineGroqDetail;

  /// No description provided for @engineNeedsKey.
  ///
  /// In en, this message translates to:
  /// **'Add an API key to use this'**
  String get engineNeedsKey;

  /// No description provided for @engineNeedsAge.
  ///
  /// In en, this message translates to:
  /// **'Confirm you are 18 or older in AI translation setup'**
  String get engineNeedsAge;

  /// No description provided for @aiOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'First-choice engine'**
  String get aiOrderTitle;

  /// No description provided for @aiOrderDetail.
  ///
  /// In en, this message translates to:
  /// **'If it hits a limit or fails, the other AI engine is tried, then ML Kit'**
  String get aiOrderDetail;

  /// No description provided for @aiOrderNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get aiOrderNone;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get settingsSectionTranslation;

  /// No description provided for @settingsTargetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Target language'**
  String get settingsTargetLanguage;

  /// No description provided for @settingsLanguageModels.
  ///
  /// In en, this message translates to:
  /// **'Language models'**
  String get settingsLanguageModels;

  /// No description provided for @settingsLanguageModelsDetail.
  ///
  /// In en, this message translates to:
  /// **'Language files for on-device translation'**
  String get settingsLanguageModelsDetail;

  /// No description provided for @settingsSectionEngine.
  ///
  /// In en, this message translates to:
  /// **'Translation engine'**
  String get settingsSectionEngine;

  /// No description provided for @settingsAiSetup.
  ///
  /// In en, this message translates to:
  /// **'AI translation setup'**
  String get settingsAiSetup;

  /// No description provided for @settingsAiSetupDetail.
  ///
  /// In en, this message translates to:
  /// **'Gemini · Groq API keys'**
  String get settingsAiSetupDetail;

  /// No description provided for @apiKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'External AI keys'**
  String get apiKeyTitle;

  /// No description provided for @apiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your Gemini API key'**
  String get apiKeyHint;

  /// No description provided for @apiKeyIntro.
  ///
  /// In en, this message translates to:
  /// **'Get your own key from Google AI Studio and paste it here. It is encrypted and stored only on this device. Translated text is sent to Google; if anything fails, ML Kit takes over.'**
  String get apiKeyIntro;

  /// No description provided for @apiKeySave.
  ///
  /// In en, this message translates to:
  /// **'Save key'**
  String get apiKeySave;

  /// No description provided for @apiKeyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove key'**
  String get apiKeyRemove;

  /// No description provided for @apiKeyRegistered.
  ///
  /// In en, this message translates to:
  /// **'A key is registered'**
  String get apiKeyRegistered;

  /// No description provided for @apiKeySavedToast.
  ///
  /// In en, this message translates to:
  /// **'Key saved'**
  String get apiKeySavedToast;

  /// No description provided for @apiKeyRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Key removed'**
  String get apiKeyRemovedToast;

  /// No description provided for @apiKeyShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get apiKeyShow;

  /// No description provided for @apiKeyHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get apiKeyHide;

  /// No description provided for @apiKeyTest.
  ///
  /// In en, this message translates to:
  /// **'Test key'**
  String get apiKeyTest;

  /// No description provided for @apiKeyTestOk.
  ///
  /// In en, this message translates to:
  /// **'The key works'**
  String get apiKeyTestOk;

  /// No description provided for @apiKeyTestFailed.
  ///
  /// In en, this message translates to:
  /// **'Rejected: {reason}'**
  String apiKeyTestFailed(String reason);

  /// No description provided for @apiKeyHintGroq.
  ///
  /// In en, this message translates to:
  /// **'Paste your Groq API key (gsk_...)'**
  String get apiKeyHintGroq;

  /// No description provided for @apiKeyIntroGroq.
  ///
  /// In en, this message translates to:
  /// **'Get your own key from the Groq Console and paste it here. It is encrypted and stored only on this device. Translated text is sent to Groq; if anything fails, ML Kit takes over.'**
  String get apiKeyIntroGroq;

  /// No description provided for @apiKeyGetGroq.
  ///
  /// In en, this message translates to:
  /// **'Get a key from the Groq Console'**
  String get apiKeyGetGroq;

  /// No description provided for @apiKeyGet.
  ///
  /// In en, this message translates to:
  /// **'Get a key from Google AI Studio'**
  String get apiKeyGet;

  /// No description provided for @apiKeyPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Key PIN lock'**
  String get apiKeyPinTitle;

  /// No description provided for @apiKeyPinDetail.
  ///
  /// In en, this message translates to:
  /// **'Ask for a 4-digit PIN before viewing, editing or deleting the key'**
  String get apiKeyPinDetail;

  /// No description provided for @apiKeyPinChange.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get apiKeyPinChange;

  /// No description provided for @apiKeyLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'API key is locked'**
  String get apiKeyLockedTitle;

  /// No description provided for @apiKeyLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to view or edit the key.'**
  String get apiKeyLockedBody;

  /// No description provided for @apiKeyUnlock.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get apiKeyUnlock;

  /// No description provided for @apiKeyPinForgot.
  ///
  /// In en, this message translates to:
  /// **'I forgot my PIN'**
  String get apiKeyPinForgot;

  /// No description provided for @pinEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get pinEnterTitle;

  /// No description provided for @pinEnterBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your 4-digit PIN.'**
  String get pinEnterBody;

  /// No description provided for @pinCurrentTitle.
  ///
  /// In en, this message translates to:
  /// **'Current PIN'**
  String get pinCurrentTitle;

  /// No description provided for @pinNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new PIN'**
  String get pinNewTitle;

  /// No description provided for @pinNewBody.
  ///
  /// In en, this message translates to:
  /// **'4 digits to lock the key.'**
  String get pinNewBody;

  /// No description provided for @pinConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN again'**
  String get pinConfirmTitle;

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get pinWrong;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t match the first PIN'**
  String get pinMismatch;

  /// No description provided for @pinResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the key and reset?'**
  String get pinResetTitle;

  /// No description provided for @pinResetBody.
  ///
  /// In en, this message translates to:
  /// **'If you forgot the PIN, the saved API key and the PIN are deleted. You\'ll need to add the key again, and the AI engine goes back to ML Kit.'**
  String get pinResetBody;

  /// No description provided for @pinResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete key and reset'**
  String get pinResetConfirm;

  /// No description provided for @pinCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pinCancel;

  /// No description provided for @aiAgeTitle.
  ///
  /// In en, this message translates to:
  /// **'I am 18 or older'**
  String get aiAgeTitle;

  /// No description provided for @aiAgeDetail.
  ///
  /// In en, this message translates to:
  /// **'Under the Gemini and Groq terms, AI translation is only for people 18 or older. Confirm to turn it on.'**
  String get aiAgeDetail;

  /// No description provided for @aiNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'About data sent'**
  String get aiNoticeTitle;

  /// No description provided for @aiNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'When AI translation is on, the text read from your screen is sent to the AI provider you chose (Google Gemini or Groq). On the Gemini free tier, Google may use it to improve and review its services. Don\'t translate screens that show passwords or personal information.'**
  String get aiNoticeBody;

  /// No description provided for @aiOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation options'**
  String get aiOptionsTitle;

  /// No description provided for @aiToneTitle.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get aiToneTitle;

  /// No description provided for @aiToneHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to AI translation only. Works best when the target language has formal and casual speech.'**
  String get aiToneHint;

  /// No description provided for @aiToneStandard.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get aiToneStandard;

  /// No description provided for @aiToneFormal.
  ///
  /// In en, this message translates to:
  /// **'Formal'**
  String get aiToneFormal;

  /// No description provided for @aiToneInformal.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get aiToneInformal;

  /// No description provided for @aiGlossaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Glossary'**
  String get aiGlossaryTitle;

  /// No description provided for @aiGlossaryDetail.
  ///
  /// In en, this message translates to:
  /// **'Always translates a term the way you set it. Only terms found in the text are sent to the AI.'**
  String get aiGlossaryDetail;

  /// No description provided for @aiGlossarySourceHint.
  ///
  /// In en, this message translates to:
  /// **'Original (e.g. Mana)'**
  String get aiGlossarySourceHint;

  /// No description provided for @aiGlossaryTargetHint.
  ///
  /// In en, this message translates to:
  /// **'Translation (e.g. 마나)'**
  String get aiGlossaryTargetHint;

  /// No description provided for @aiGlossaryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add term'**
  String get aiGlossaryAdd;

  /// No description provided for @aiGlossaryRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get aiGlossaryRemove;

  /// No description provided for @aiGlossaryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No terms yet'**
  String get aiGlossaryEmpty;

  /// No description provided for @aiGlossaryFull.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {max} terms'**
  String aiGlossaryFull(int max);

  /// No description provided for @settingsSectionCapture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get settingsSectionCapture;

  /// No description provided for @settingsDefaultCaptureMode.
  ///
  /// In en, this message translates to:
  /// **'Default capture mode'**
  String get settingsDefaultCaptureMode;

  /// No description provided for @settingsResetFixedRegion.
  ///
  /// In en, this message translates to:
  /// **'Reset fixed area'**
  String get settingsResetFixedRegion;

  /// No description provided for @settingsResetFixedRegionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No fixed area saved'**
  String get settingsResetFixedRegionEmpty;

  /// No description provided for @settingsSectionDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get settingsSectionDisplay;

  /// No description provided for @settingsDisplayMode.
  ///
  /// In en, this message translates to:
  /// **'Show results as'**
  String get settingsDisplayMode;

  /// No description provided for @displayModeList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get displayModeList;

  /// No description provided for @displayModeParagraph.
  ///
  /// In en, this message translates to:
  /// **'Paragraph'**
  String get displayModeParagraph;

  /// No description provided for @displayModeOverlay.
  ///
  /// In en, this message translates to:
  /// **'Over original'**
  String get displayModeOverlay;

  /// No description provided for @settingsButtonSize.
  ///
  /// In en, this message translates to:
  /// **'Floating button size'**
  String get settingsButtonSize;

  /// No description provided for @settingsButtonOpacity.
  ///
  /// In en, this message translates to:
  /// **'Floating button opacity'**
  String get settingsButtonOpacity;

  /// No description provided for @settingsQuickLanguages.
  ///
  /// In en, this message translates to:
  /// **'Quick languages'**
  String get settingsQuickLanguages;

  /// No description provided for @settingsQuickLanguagesDetail.
  ///
  /// In en, this message translates to:
  /// **'Languages shown in the floating button\'s long-press menu'**
  String get settingsQuickLanguagesDetail;

  /// No description provided for @quickLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit quick languages'**
  String get quickLanguagesTitle;

  /// No description provided for @quickLanguagesHint.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max} selected, at least {min}. Tap to toggle.'**
  String quickLanguagesHint(int count, int max, int min);

  /// No description provided for @settingsSectionAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto translate'**
  String get settingsSectionAuto;

  /// No description provided for @settingsAutoTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate automatically when the screen changes'**
  String get settingsAutoTranslate;

  /// No description provided for @settingsAutoTranslateDetail.
  ///
  /// In en, this message translates to:
  /// **'After a translation, lightly watches the screen and starts translating as soon as the text changes or scrolling stops. Unchanged text is skipped. Leaving it on uses more battery and may warm the device.'**
  String get settingsAutoTranslateDetail;

  /// No description provided for @settingsAutoTranslateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Only available when the capture area is full screen or a fixed area.'**
  String get settingsAutoTranslateUnavailable;

  /// No description provided for @settingsAutoTranslateOverlayOnly.
  ///
  /// In en, this message translates to:
  /// **'Only available when results are shown over the text (overlay).'**
  String get settingsAutoTranslateOverlayOnly;

  /// No description provided for @settingsAutoTranslateTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Auto translate was turned off for this display'**
  String get settingsAutoTranslateTurnedOff;

  /// No description provided for @settingsHideOverlayOnly.
  ///
  /// In en, this message translates to:
  /// **'Over-text display only'**
  String get settingsHideOverlayOnly;

  /// No description provided for @settingsAutoShowDelay.
  ///
  /// In en, this message translates to:
  /// **'Show the new translation (after you stop)'**
  String get settingsAutoShowDelay;

  /// No description provided for @settingsHideAfterInteraction.
  ///
  /// In en, this message translates to:
  /// **'Close the result after you touch the screen'**
  String get settingsHideAfterInteraction;

  /// No description provided for @settingsAutoInstant.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get settingsAutoInstant;

  /// No description provided for @settingsAutoNever.
  ///
  /// In en, this message translates to:
  /// **'Close manually'**
  String get settingsAutoNever;

  /// No description provided for @secondsShort.
  ///
  /// In en, this message translates to:
  /// **'{value}s'**
  String secondsShort(String value);

  /// No description provided for @settingsSectionEtc.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get settingsSectionEtc;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @modelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Language models'**
  String get modelsTitle;

  /// No description provided for @modelsHeadline.
  ///
  /// In en, this message translates to:
  /// **'On-device languages'**
  String get modelsHeadline;

  /// No description provided for @modelsHighlight.
  ///
  /// In en, this message translates to:
  /// **'On-device'**
  String get modelsHighlight;

  /// No description provided for @modelsBody.
  ///
  /// In en, this message translates to:
  /// **'About 30MB per language. Once downloaded, translation works offline.'**
  String get modelsBody;

  /// No description provided for @modelsWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Download on Wi-Fi only'**
  String get modelsWifiOnly;

  /// No description provided for @modelsWifiOnlyDetail.
  ///
  /// In en, this message translates to:
  /// **'Won\'t use mobile data'**
  String get modelsWifiOnlyDetail;

  /// No description provided for @modelsInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get modelsInstalled;

  /// No description provided for @modelsNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get modelsNotInstalled;

  /// No description provided for @modelsDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get modelsDownloading;

  /// No description provided for @modelsDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your connection'**
  String get modelsDownloadFailed;

  /// No description provided for @modelsSize.
  ///
  /// In en, this message translates to:
  /// **'About {size}MB'**
  String modelsSize(int size);

  /// No description provided for @modelsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get modelsDownload;

  /// No description provided for @modelsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get modelsDelete;

  /// No description provided for @modelsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get modelsCancel;

  /// No description provided for @modelsSectionInstalled.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get modelsSectionInstalled;

  /// No description provided for @modelsSectionAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get modelsSectionAvailable;

  /// No description provided for @modelsTargetOnly.
  ///
  /// In en, this message translates to:
  /// **'Target only'**
  String get modelsTargetOnly;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get aboutPrivacy;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get aboutLicenses;

  /// No description provided for @aboutPending.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get aboutPending;

  /// No description provided for @vocabTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get vocabTitle;

  /// No description provided for @vocabHomeHint.
  ///
  /// In en, this message translates to:
  /// **'Browse the words you saved'**
  String get vocabHomeHint;

  /// No description provided for @vocabEmpty.
  ///
  /// In en, this message translates to:
  /// **'No word lists yet'**
  String get vocabEmpty;

  /// No description provided for @vocabEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Create one to save words while you translate'**
  String get vocabEmptyHint;

  /// No description provided for @vocabNewBook.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get vocabNewBook;

  /// No description provided for @vocabNameHint.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get vocabNameHint;

  /// No description provided for @vocabCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get vocabCreate;

  /// No description provided for @vocabRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get vocabRename;

  /// No description provided for @vocabDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get vocabDelete;

  /// No description provided for @vocabCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get vocabCancel;

  /// No description provided for @vocabSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get vocabSave;

  /// No description provided for @vocabNameTaken.
  ///
  /// In en, this message translates to:
  /// **'A list with this name already exists'**
  String get vocabNameTaken;

  /// No description provided for @vocabWordCount.
  ///
  /// In en, this message translates to:
  /// **'Words: {count}'**
  String vocabWordCount(int count);

  /// No description provided for @vocabMemorizedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} memorized'**
  String vocabMemorizedCount(int count);

  /// No description provided for @vocabDeleteBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String vocabDeleteBookTitle(String name);

  /// No description provided for @vocabDeleteBookBody.
  ///
  /// In en, this message translates to:
  /// **'Only this wordbook goes away. Words that are also in other wordbooks stay; words found nowhere else are deleted too.'**
  String get vocabDeleteBookBody;

  /// No description provided for @vocabSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search words'**
  String get vocabSearchHint;

  /// No description provided for @vocabSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get vocabSortNewest;

  /// No description provided for @vocabSortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get vocabSortOldest;

  /// No description provided for @vocabSortAlphabetical.
  ///
  /// In en, this message translates to:
  /// **'A–Z'**
  String get vocabSortAlphabetical;

  /// No description provided for @vocabSortAccuracyHigh.
  ///
  /// In en, this message translates to:
  /// **'Accuracy: high to low'**
  String get vocabSortAccuracyHigh;

  /// No description provided for @vocabSortAccuracyLow.
  ///
  /// In en, this message translates to:
  /// **'Accuracy: low to high'**
  String get vocabSortAccuracyLow;

  /// No description provided for @vocabSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get vocabSortLabel;

  /// No description provided for @vocabFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get vocabFilterLabel;

  /// No description provided for @vocabFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vocabFilterAll;

  /// No description provided for @vocabFilterNotStudied.
  ///
  /// In en, this message translates to:
  /// **'Not studied yet'**
  String get vocabFilterNotStudied;

  /// No description provided for @vocabFilterLow.
  ///
  /// In en, this message translates to:
  /// **'Under 50%'**
  String get vocabFilterLow;

  /// No description provided for @vocabFilterMid.
  ///
  /// In en, this message translates to:
  /// **'50-80%'**
  String get vocabFilterMid;

  /// No description provided for @vocabFilterHigh.
  ///
  /// In en, this message translates to:
  /// **'80% or more'**
  String get vocabFilterHigh;

  /// No description provided for @vocabAccuracy.
  ///
  /// In en, this message translates to:
  /// **'{percent}% correct'**
  String vocabAccuracy(int percent);

  /// No description provided for @vocabAccuracyDetail.
  ///
  /// In en, this message translates to:
  /// **'{correct}/{attempt}'**
  String vocabAccuracyDetail(int correct, int attempt);

  /// No description provided for @vocabBookAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Overall {percent}% correct ({correct}/{attempt})'**
  String vocabBookAccuracy(int percent, int correct, int attempt);

  /// No description provided for @vocabNoWords.
  ///
  /// In en, this message translates to:
  /// **'This list is empty'**
  String get vocabNoWords;

  /// No description provided for @vocabSearchBooks.
  ///
  /// In en, this message translates to:
  /// **'Wordbooks'**
  String get vocabSearchBooks;

  /// No description provided for @vocabSearchWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get vocabSearchWords;

  /// No description provided for @vocabNoResult.
  ///
  /// In en, this message translates to:
  /// **'No matching words'**
  String get vocabNoResult;

  /// No description provided for @vocabMove.
  ///
  /// In en, this message translates to:
  /// **'Move to another list'**
  String get vocabMove;

  /// No description provided for @vocabMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get vocabMoveTitle;

  /// No description provided for @vocabMoveNoOther.
  ///
  /// In en, this message translates to:
  /// **'There is no other list to move to'**
  String get vocabMoveNoOther;

  /// No description provided for @vocabMemorizedLabel.
  ///
  /// In en, this message translates to:
  /// **'Memorized'**
  String get vocabMemorizedLabel;

  /// No description provided for @vocabWordDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get vocabWordDetailTitle;

  /// No description provided for @vocabMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get vocabMeaning;

  /// No description provided for @vocabPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get vocabPronunciation;

  /// No description provided for @vocabPartOfSpeech.
  ///
  /// In en, this message translates to:
  /// **'Part of speech'**
  String get vocabPartOfSpeech;

  /// No description provided for @vocabContextMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning in context'**
  String get vocabContextMeaning;

  /// No description provided for @vocabSentence.
  ///
  /// In en, this message translates to:
  /// **'Example from the screen'**
  String get vocabSentence;

  /// No description provided for @vocabSourceApp.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get vocabSourceApp;

  /// No description provided for @vocabSavedAt.
  ///
  /// In en, this message translates to:
  /// **'Saved on'**
  String get vocabSavedAt;

  /// No description provided for @vocabAddTo.
  ///
  /// In en, this message translates to:
  /// **'Also add to another list'**
  String get vocabAddTo;

  /// No description provided for @vocabAddToTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to'**
  String get vocabAddToTitle;

  /// No description provided for @vocabAddedToast.
  ///
  /// In en, this message translates to:
  /// **'Added to the list'**
  String get vocabAddedToast;

  /// No description provided for @vocabAddDuplicate.
  ///
  /// In en, this message translates to:
  /// **'That list already has this word'**
  String get vocabAddDuplicate;

  /// No description provided for @vocabRemoveFromBook.
  ///
  /// In en, this message translates to:
  /// **'Remove from wordbook'**
  String get vocabRemoveFromBook;

  /// No description provided for @vocabRemoveFromBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove from this list?'**
  String get vocabRemoveFromBookTitle;

  /// No description provided for @vocabAddMeaning.
  ///
  /// In en, this message translates to:
  /// **'Add meaning'**
  String get vocabAddMeaning;

  /// No description provided for @vocabAddMeaningTitle.
  ///
  /// In en, this message translates to:
  /// **'Add meaning'**
  String get vocabAddMeaningTitle;

  /// No description provided for @vocabEditMeaningTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit meaning'**
  String get vocabEditMeaningTitle;

  /// No description provided for @vocabSameWordTitle.
  ///
  /// In en, this message translates to:
  /// **'This word is already saved'**
  String get vocabSameWordTitle;

  /// No description provided for @vocabSameWordAdd.
  ///
  /// In en, this message translates to:
  /// **'Add meaning'**
  String get vocabSameWordAdd;

  /// No description provided for @vocabAlreadyInBook.
  ///
  /// In en, this message translates to:
  /// **'This word is already in this list'**
  String get vocabAlreadyInBook;

  /// No description provided for @vocabMeaningDuplicate.
  ///
  /// In en, this message translates to:
  /// **'That meaning already exists'**
  String get vocabMeaningDuplicate;

  /// No description provided for @vocabMeaningLast.
  ///
  /// In en, this message translates to:
  /// **'You can\'t delete the last meaning'**
  String get vocabMeaningLast;

  /// No description provided for @vocabMeaningDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this meaning?'**
  String get vocabMeaningDeleteTitle;

  /// No description provided for @vocabProgressByBook.
  ///
  /// In en, this message translates to:
  /// **'Progress by list'**
  String get vocabProgressByBook;

  /// No description provided for @vocabMemorizedShort.
  ///
  /// In en, this message translates to:
  /// **'Memorized'**
  String get vocabMemorizedShort;

  /// No description provided for @vocabNotMemorizedShort.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get vocabNotMemorizedShort;

  /// No description provided for @vocabMeaningN.
  ///
  /// In en, this message translates to:
  /// **'Meaning {n}'**
  String vocabMeaningN(int n);

  /// No description provided for @vocabSameWordMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a meaning to “{word}”?\nExisting: {meanings}'**
  String vocabSameWordMessage(String word, String meanings);

  /// No description provided for @vocabAllWords.
  ///
  /// In en, this message translates to:
  /// **'All words'**
  String get vocabAllWords;

  /// No description provided for @vocabAllWordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String vocabAllWordsCount(int count);

  /// No description provided for @vocabMoreMeanings.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String vocabMoreMeanings(int count);

  /// No description provided for @vocabOverallAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Overall accuracy {percent}% ({correct}/{attempt})'**
  String vocabOverallAccuracy(int percent, int correct, int attempt);

  /// No description provided for @vocabDeleteWord.
  ///
  /// In en, this message translates to:
  /// **'Delete word'**
  String get vocabDeleteWord;

  /// No description provided for @vocabDeleteWordTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this word?'**
  String get vocabDeleteWordTitle;

  /// No description provided for @vocabWordGone.
  ///
  /// In en, this message translates to:
  /// **'This word was already deleted'**
  String get vocabWordGone;

  /// No description provided for @vocabAddWord.
  ///
  /// In en, this message translates to:
  /// **'Add word'**
  String get vocabAddWord;

  /// No description provided for @vocabAddToBook.
  ///
  /// In en, this message translates to:
  /// **'Add to wordbook'**
  String get vocabAddToBook;

  /// No description provided for @vocabWordHint.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get vocabWordHint;

  /// No description provided for @vocabMeaningHint.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get vocabMeaningHint;

  /// No description provided for @vocabPronunciationHint.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation (optional)'**
  String get vocabPronunciationHint;

  /// No description provided for @vocabPartOfSpeechHint.
  ///
  /// In en, this message translates to:
  /// **'Part of speech (optional)'**
  String get vocabPartOfSpeechHint;

  /// No description provided for @vocabContextMeaningHint.
  ///
  /// In en, this message translates to:
  /// **'Meaning in context (optional)'**
  String get vocabContextMeaningHint;

  /// No description provided for @vocabSentenceHint.
  ///
  /// In en, this message translates to:
  /// **'Example sentence (optional)'**
  String get vocabSentenceHint;

  /// No description provided for @vocabOptPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get vocabOptPronunciation;

  /// No description provided for @vocabOptPartOfSpeech.
  ///
  /// In en, this message translates to:
  /// **'Part of speech'**
  String get vocabOptPartOfSpeech;

  /// No description provided for @vocabOptContextMeaning.
  ///
  /// In en, this message translates to:
  /// **'Context meaning'**
  String get vocabOptContextMeaning;

  /// No description provided for @vocabOptSentence.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get vocabOptSentence;

  /// No description provided for @vocabOptRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get vocabOptRemove;

  /// No description provided for @vocabSaveTo.
  ///
  /// In en, this message translates to:
  /// **'Save to'**
  String get vocabSaveTo;

  /// No description provided for @vocabSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to ‘{name}’'**
  String vocabSavedTo(String name);

  /// No description provided for @vocabEditWord.
  ///
  /// In en, this message translates to:
  /// **'Edit word'**
  String get vocabEditWord;

  /// No description provided for @vocabEdited.
  ///
  /// In en, this message translates to:
  /// **'Word updated'**
  String get vocabEdited;

  /// No description provided for @vocabEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update. Check whether this word already exists in the wordbook'**
  String get vocabEditFailed;

  /// No description provided for @vocabSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check the word and meaning'**
  String get vocabSaveFailed;

  /// No description provided for @vocabHistoryAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a word from history'**
  String get vocabHistoryAddTitle;

  /// No description provided for @learnTitle.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get learnTitle;

  /// No description provided for @learnPickBook.
  ///
  /// In en, this message translates to:
  /// **'Word list to study'**
  String get learnPickBook;

  /// No description provided for @learnNoBooks.
  ///
  /// In en, this message translates to:
  /// **'No word lists yet'**
  String get learnNoBooks;

  /// No description provided for @learnNoBooksHint.
  ///
  /// In en, this message translates to:
  /// **'Save words from a translation result or history and you can study them here'**
  String get learnNoBooksHint;

  /// No description provided for @learnPickBookHint.
  ///
  /// In en, this message translates to:
  /// **'Pick one or more word lists to study together.'**
  String get learnPickBookHint;

  /// No description provided for @learnPickBookDone.
  ///
  /// In en, this message translates to:
  /// **'Done · {count} selected'**
  String learnPickBookDone(int count);

  /// No description provided for @learnBook.
  ///
  /// In en, this message translates to:
  /// **'Word list'**
  String get learnBook;

  /// No description provided for @learnBookStats.
  ///
  /// In en, this message translates to:
  /// **'Words: {count} · {memorized} memorized'**
  String learnBookStats(int count, int memorized);

  /// No description provided for @learnTypes.
  ///
  /// In en, this message translates to:
  /// **'Study type'**
  String get learnTypes;

  /// No description provided for @learnTest.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get learnTest;

  /// No description provided for @learnTestHint.
  ///
  /// In en, this message translates to:
  /// **'Choices · typing'**
  String get learnTestHint;

  /// No description provided for @learnTestNeedWords.
  ///
  /// In en, this message translates to:
  /// **'Save at least one word to take it'**
  String get learnTestNeedWords;

  /// No description provided for @learnCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get learnCards;

  /// No description provided for @learnGames.
  ///
  /// In en, this message translates to:
  /// **'Mini games'**
  String get learnGames;

  /// No description provided for @learnMatch.
  ///
  /// In en, this message translates to:
  /// **'Matching'**
  String get learnMatch;

  /// No description provided for @learnCardsHint.
  ///
  /// In en, this message translates to:
  /// **'Flip to memorize'**
  String get learnCardsHint;

  /// No description provided for @cardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get cardsTitle;

  /// No description provided for @cardsProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String cardsProgress(int current, int total);

  /// No description provided for @cardsUnknownCount.
  ///
  /// In en, this message translates to:
  /// **'Not yet {count}'**
  String cardsUnknownCount(int count);

  /// No description provided for @cardsKnownCount.
  ///
  /// In en, this message translates to:
  /// **'Known {count}'**
  String cardsKnownCount(int count);

  /// No description provided for @cardsFlipHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to flip'**
  String get cardsFlipHint;

  /// No description provided for @cardsSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe left if not yet, right if you know it'**
  String get cardsSwipeHint;

  /// No description provided for @cardsKnown.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get cardsKnown;

  /// No description provided for @cardsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get cardsUnknown;

  /// No description provided for @cardsResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Flashcard results'**
  String get cardsResultTitle;

  /// No description provided for @cardsResultSummary.
  ///
  /// In en, this message translates to:
  /// **'{known} known, {unknown} to review'**
  String cardsResultSummary(int known, int unknown);

  /// No description provided for @cardsAllKnown.
  ///
  /// In en, this message translates to:
  /// **'You know them all!'**
  String get cardsAllKnown;

  /// No description provided for @cardsReviewUnknown.
  ///
  /// In en, this message translates to:
  /// **'Review only the ones I missed'**
  String get cardsReviewUnknown;

  /// No description provided for @cardsRestart.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get cardsRestart;

  /// No description provided for @cardsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get cardsDone;

  /// No description provided for @cardsUnknownWords.
  ///
  /// In en, this message translates to:
  /// **'Words to review'**
  String get cardsUnknownWords;

  /// No description provided for @learnMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Draw lines'**
  String get learnMatchHint;

  /// No description provided for @learnFall.
  ///
  /// In en, this message translates to:
  /// **'Falling words'**
  String get learnFall;

  /// No description provided for @learnAssemble.
  ///
  /// In en, this message translates to:
  /// **'Word assembly'**
  String get learnAssemble;

  /// No description provided for @matchTitle.
  ///
  /// In en, this message translates to:
  /// **'Matching'**
  String get matchTitle;

  /// No description provided for @matchScore.
  ///
  /// In en, this message translates to:
  /// **'Score {score}'**
  String matchScore(int score);

  /// No description provided for @matchRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} words left'**
  String matchRemaining(int count);

  /// No description provided for @matchHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a word onto its meaning'**
  String get matchHint;

  /// No description provided for @matchResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Line match results'**
  String get matchResultTitle;

  /// No description provided for @matchRetry.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get matchRetry;

  /// No description provided for @learnFallHint.
  ///
  /// In en, this message translates to:
  /// **'Typing game'**
  String get learnFallHint;

  /// No description provided for @fallTitle.
  ///
  /// In en, this message translates to:
  /// **'Falling words'**
  String get fallTitle;

  /// No description provided for @fallRules.
  ///
  /// In en, this message translates to:
  /// **'You lose a life when a block hits the bottom. 3 lives, and it speeds up'**
  String get fallRules;

  /// No description provided for @fallModeMeaning.
  ///
  /// In en, this message translates to:
  /// **'Word → meaning'**
  String get fallModeMeaning;

  /// No description provided for @fallModeSpelling.
  ///
  /// In en, this message translates to:
  /// **'Meaning → spelling'**
  String get fallModeSpelling;

  /// No description provided for @fallModeMeaningHint.
  ///
  /// In en, this message translates to:
  /// **'Type the meaning of the falling word. For meanings split by commas, one is enough'**
  String get fallModeMeaningHint;

  /// No description provided for @fallModeSpellingHint.
  ///
  /// In en, this message translates to:
  /// **'Type the word for the falling meaning. Case is ignored'**
  String get fallModeSpellingHint;

  /// No description provided for @fallInputMeaning.
  ///
  /// In en, this message translates to:
  /// **'Type the meaning'**
  String get fallInputMeaning;

  /// No description provided for @fallInputSpelling.
  ///
  /// In en, this message translates to:
  /// **'Type the word'**
  String get fallInputSpelling;

  /// No description provided for @fallResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Falling words results'**
  String get fallResultTitle;

  /// No description provided for @fallDestroyed.
  ///
  /// In en, this message translates to:
  /// **'{count} destroyed'**
  String fallDestroyed(int count);

  /// No description provided for @fallSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get fallSend;

  /// No description provided for @fallSpeed.
  ///
  /// In en, this message translates to:
  /// **'Falling speed'**
  String get fallSpeed;

  /// No description provided for @fallSpeedValue.
  ///
  /// In en, this message translates to:
  /// **'{value}x'**
  String fallSpeedValue(String value);

  /// No description provided for @fallSlow.
  ///
  /// In en, this message translates to:
  /// **'Slower'**
  String get fallSlow;

  /// No description provided for @fallFast.
  ///
  /// In en, this message translates to:
  /// **'Faster'**
  String get fallFast;

  /// No description provided for @fallCombo.
  ///
  /// In en, this message translates to:
  /// **'{count} combo'**
  String fallCombo(int count);

  /// No description provided for @fallMissedWords.
  ///
  /// In en, this message translates to:
  /// **'Missed words'**
  String get fallMissedWords;

  /// No description provided for @learnAssembleHint.
  ///
  /// In en, this message translates to:
  /// **'Put pieces together'**
  String get learnAssembleHint;

  /// No description provided for @assembleTitle.
  ///
  /// In en, this message translates to:
  /// **'Word assembly'**
  String get assembleTitle;

  /// No description provided for @assembleModePieces.
  ///
  /// In en, this message translates to:
  /// **'Pick pieces'**
  String get assembleModePieces;

  /// No description provided for @assembleModeLetters.
  ///
  /// In en, this message translates to:
  /// **'Order letters'**
  String get assembleModeLetters;

  /// No description provided for @assembleModePiecesHint.
  ///
  /// In en, this message translates to:
  /// **'Start from an empty slot and pick piece cards to build the word. Pieces of other words are mixed in as decoys'**
  String get assembleModePiecesHint;

  /// No description provided for @assembleModeLettersHint.
  ///
  /// In en, this message translates to:
  /// **'Shuffled letters sit in one row. Drag letters to swap places until the word is right. No cards to pick'**
  String get assembleModeLettersHint;

  /// No description provided for @assembleSlot.
  ///
  /// In en, this message translates to:
  /// **'Your word'**
  String get assembleSlot;

  /// No description provided for @assembleSlotHint.
  ///
  /// In en, this message translates to:
  /// **'Drag cards in here'**
  String get assembleSlotHint;

  /// No description provided for @assembleCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get assembleCards;

  /// No description provided for @assembleSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Put the letters in order'**
  String get assembleSortTitle;

  /// No description provided for @assembleSortHint.
  ///
  /// In en, this message translates to:
  /// **'Drag letters to swap places, or tap two letters in turn'**
  String get assembleSortHint;

  /// No description provided for @assembleUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get assembleUndo;

  /// No description provided for @assembleDragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag cards in, or tap to fill. Drag a placed card to reorder'**
  String get assembleDragHint;

  /// No description provided for @assembleResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Word assembly results'**
  String get assembleResultTitle;

  /// No description provided for @wotdSpeak.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get wotdSpeak;

  /// No description provided for @wotdTitle.
  ///
  /// In en, this message translates to:
  /// **'Word of the day'**
  String get wotdTitle;

  /// No description provided for @wotdAnother.
  ///
  /// In en, this message translates to:
  /// **'Another word'**
  String get wotdAnother;

  /// No description provided for @wotdReveal.
  ///
  /// In en, this message translates to:
  /// **'Show meaning'**
  String get wotdReveal;

  /// No description provided for @learnComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get learnComingSoon;

  /// No description provided for @testTitle.
  ///
  /// In en, this message translates to:
  /// **'Word test'**
  String get testTitle;

  /// No description provided for @testStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get testStart;

  /// No description provided for @testQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'Questions: {count}'**
  String testQuestionCount(int count);

  /// No description provided for @testMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get testMode;

  /// No description provided for @testModeChoice.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice'**
  String get testModeChoice;

  /// No description provided for @testModeTyping.
  ///
  /// In en, this message translates to:
  /// **'Type it'**
  String get testModeTyping;

  /// No description provided for @testModeChoiceHint.
  ///
  /// In en, this message translates to:
  /// **'See a word and pick its meaning from 4 choices'**
  String get testModeChoiceHint;

  /// No description provided for @testModeTypingHint.
  ///
  /// In en, this message translates to:
  /// **'See a meaning and type the word. Case and surrounding spaces are ignored'**
  String get testModeTypingHint;

  /// No description provided for @testChoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice needs at least {min} words across your word lists'**
  String testChoiceUnavailable(int min);

  /// No description provided for @testCannotStart.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t make questions. Save more words first'**
  String get testCannotStart;

  /// No description provided for @testProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String testProgress(int current, int total);

  /// No description provided for @testCorrectSoFar.
  ///
  /// In en, this message translates to:
  /// **'Correct: {count}'**
  String testCorrectSoFar(int count);

  /// No description provided for @testPromptMeaning.
  ///
  /// In en, this message translates to:
  /// **'Type the matching word'**
  String get testPromptMeaning;

  /// No description provided for @testPromptWord.
  ///
  /// In en, this message translates to:
  /// **'What does it mean?'**
  String get testPromptWord;

  /// No description provided for @testAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Type the word'**
  String get testAnswerHint;

  /// No description provided for @testSubmit.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get testSubmit;

  /// No description provided for @testNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get testNext;

  /// No description provided for @testSeeResult.
  ///
  /// In en, this message translates to:
  /// **'See result'**
  String get testSeeResult;

  /// No description provided for @testCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get testCorrect;

  /// No description provided for @testWrongTitle.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get testWrongTitle;

  /// No description provided for @testAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get testAnswerLabel;

  /// No description provided for @testWrong.
  ///
  /// In en, this message translates to:
  /// **'Answer: {answer}'**
  String testWrong(String answer);

  /// No description provided for @testResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Test result'**
  String get testResultTitle;

  /// No description provided for @testScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} / {total}'**
  String testScore(int correct, int total);

  /// No description provided for @testPerfect.
  ///
  /// In en, this message translates to:
  /// **'You got them all!'**
  String get testPerfect;

  /// No description provided for @testWrongCount.
  ///
  /// In en, this message translates to:
  /// **'Missed words: {count}'**
  String testWrongCount(int count);

  /// No description provided for @testWrongWords.
  ///
  /// In en, this message translates to:
  /// **'Missed words'**
  String get testWrongWords;

  /// No description provided for @testYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer: {answer}'**
  String testYourAnswer(String answer);

  /// No description provided for @testRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get testRetry;

  /// No description provided for @testRetryWrong.
  ///
  /// In en, this message translates to:
  /// **'Retry wrong words'**
  String get testRetryWrong;

  /// No description provided for @testDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get testDone;

  /// No description provided for @vocabStudy.
  ///
  /// In en, this message translates to:
  /// **'Study words'**
  String get vocabStudy;

  /// No description provided for @vocabStudyHint.
  ///
  /// In en, this message translates to:
  /// **'Check what you know with a word test'**
  String get vocabStudyHint;

  /// No description provided for @engineGemma.
  ///
  /// In en, this message translates to:
  /// **'Gemma (on-device AI)'**
  String get engineGemma;

  /// No description provided for @engineGemmaDetail.
  ///
  /// In en, this message translates to:
  /// **'AI translation on your phone · no key or internet · model download required'**
  String get engineGemmaDetail;

  /// No description provided for @engineNeedsModel.
  ///
  /// In en, this message translates to:
  /// **'Download the Gemma model first'**
  String get engineNeedsModel;

  /// No description provided for @settingsGemma.
  ///
  /// In en, this message translates to:
  /// **'Gemma model'**
  String get settingsGemma;

  /// No description provided for @settingsGemmaDetail.
  ///
  /// In en, this message translates to:
  /// **'Download or delete the on-device AI model'**
  String get settingsGemmaDetail;

  /// No description provided for @gemmaTitle.
  ///
  /// In en, this message translates to:
  /// **'On-device AI'**
  String get gemmaTitle;

  /// No description provided for @gemmaIntro.
  ///
  /// In en, this message translates to:
  /// **'The Gemma AI model translates right on your phone, so the text is never sent over the internet and no API key is needed. You download the model once, and the phone may get slow or warm while translating.'**
  String get gemmaIntro;

  /// No description provided for @gemmaModelName.
  ///
  /// In en, this message translates to:
  /// **'Gemma 3 1B (int4)'**
  String get gemmaModelName;

  /// No description provided for @gemmaStateReady.
  ///
  /// In en, this message translates to:
  /// **'Downloaded · ready to use'**
  String get gemmaStateReady;

  /// No description provided for @gemmaStateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {percent}% · about {size}MB'**
  String gemmaStateDownloading(int percent, int size);

  /// No description provided for @gemmaStateNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded · about {size}MB'**
  String gemmaStateNotDownloaded(int size);

  /// No description provided for @gemmaCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get gemmaCancel;

  /// No description provided for @gemmaResume.
  ///
  /// In en, this message translates to:
  /// **'Resume download'**
  String get gemmaResume;

  /// No description provided for @gemmaDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the Gemma model?'**
  String get gemmaDeleteTitle;

  /// No description provided for @gemmaDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The model file is removed from this phone. You will need to download it again to use it.'**
  String get gemmaDeleteBody;

  /// No description provided for @gemmaUse.
  ///
  /// In en, this message translates to:
  /// **'Translate with Gemma'**
  String get gemmaUse;

  /// No description provided for @gemmaUseDetail.
  ///
  /// In en, this message translates to:
  /// **'When on, Gemma is tried first. If it fails, the other AI engine and then ML Kit take over'**
  String get gemmaUseDetail;

  /// No description provided for @gemmaRamLow.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s memory ({device}GB) is too low to run the model. At least {min}GB is needed.'**
  String gemmaRamLow(String device, String min);

  /// No description provided for @gemmaTokenTitle.
  ///
  /// In en, this message translates to:
  /// **'Hugging Face token'**
  String get gemmaTokenTitle;

  /// No description provided for @gemmaTokenIntro.
  ///
  /// In en, this message translates to:
  /// **'The Gemma model can only be downloaded after you accept its terms. 1) Sign in to Hugging Face and accept the Gemma terms on the model page, 2) create a Read token and paste it below. The token is encrypted and stays on this phone.'**
  String get gemmaTokenIntro;

  /// No description provided for @gemmaTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Hugging Face token (hf_...)'**
  String get gemmaTokenHint;

  /// No description provided for @gemmaTokenSavedHint.
  ///
  /// In en, this message translates to:
  /// **'A token is saved · paste a new one to replace it'**
  String get gemmaTokenSavedHint;

  /// No description provided for @gemmaTokenSaved.
  ///
  /// In en, this message translates to:
  /// **'Token saved'**
  String get gemmaTokenSaved;

  /// No description provided for @gemmaTokenRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove saved token'**
  String get gemmaTokenRemove;

  /// No description provided for @gemmaLicenseLink.
  ///
  /// In en, this message translates to:
  /// **'Accept the terms on the model page'**
  String get gemmaLicenseLink;

  /// No description provided for @gemmaTokenLink.
  ///
  /// In en, this message translates to:
  /// **'Create a token on Hugging Face'**
  String get gemmaTokenLink;

  /// No description provided for @gemmaErrorToken.
  ///
  /// In en, this message translates to:
  /// **'A Hugging Face token is needed to download the model. Paste and save one, then try again.'**
  String get gemmaErrorToken;

  /// No description provided for @gemmaErrorLicense.
  ///
  /// In en, this message translates to:
  /// **'Your token works, but you have not accepted the Gemma terms yet. Accept them on the model page, then try again.'**
  String get gemmaErrorLicense;

  /// No description provided for @gemmaErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your connection, or connect to Wi-Fi if downloads are Wi-Fi only.'**
  String get gemmaErrorNetwork;

  /// No description provided for @gemmaErrorSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage. Free some space and try again.'**
  String get gemmaErrorSpace;

  /// No description provided for @gemmaErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Could not download the model. Please try again later.'**
  String get gemmaErrorUnknown;

  /// No description provided for @gemmaFootnote.
  ///
  /// In en, this message translates to:
  /// **'The model stays on this device and translates offline. The Gemma Terms of Use apply.'**
  String get gemmaFootnote;

  /// No description provided for @navVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get navVocabulary;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @homeSectionStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get homeSectionStudy;

  /// No description provided for @homeStudySummary.
  ///
  /// In en, this message translates to:
  /// **'{books} wordbooks · {words} words'**
  String homeStudySummary(int books, int words);

  /// No description provided for @homeStudyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Save words from translations to study them here'**
  String get homeStudyEmpty;

  /// No description provided for @homeStudyStart.
  ///
  /// In en, this message translates to:
  /// **'Start studying'**
  String get homeStudyStart;

  /// No description provided for @settingsSectionTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsSectionTheme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @homeStudyRecord.
  ///
  /// In en, this message translates to:
  /// **'Study record'**
  String get homeStudyRecord;

  /// No description provided for @homeStatMemorized.
  ///
  /// In en, this message translates to:
  /// **'Words memorized'**
  String get homeStatMemorized;

  /// No description provided for @homeStreakUnit.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get homeStreakUnit;

  /// No description provided for @homeStreakStart.
  ///
  /// In en, this message translates to:
  /// **'Study today to start your streak'**
  String get homeStreakStart;

  /// No description provided for @homeStreakKeep.
  ///
  /// In en, this message translates to:
  /// **'Study today to keep your streak'**
  String get homeStreakKeep;

  /// No description provided for @homeStreakDone.
  ///
  /// In en, this message translates to:
  /// **'Done for today!'**
  String get homeStreakDone;

  /// No description provided for @homeStreakBest.
  ///
  /// In en, this message translates to:
  /// **'Best {days} days'**
  String homeStreakBest(int days);

  /// No description provided for @homeMemorizedOf.
  ///
  /// In en, this message translates to:
  /// **'of {words} words'**
  String homeMemorizedOf(int words);

  /// No description provided for @homeRankTitle.
  ///
  /// In en, this message translates to:
  /// **'My wordbook ranking'**
  String get homeRankTitle;

  /// No description provided for @homeRankCount.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String homeRankCount(int count);

  /// No description provided for @navTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get navTranslate;

  /// No description provided for @navTranslateRun.
  ///
  /// In en, this message translates to:
  /// **'Start translating'**
  String get navTranslateRun;

  /// No description provided for @navTranslateSettings.
  ///
  /// In en, this message translates to:
  /// **'Translation settings'**
  String get navTranslateSettings;

  /// No description provided for @navTranslateStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get navTranslateStop;

  /// No description provided for @homeLearnModes.
  ///
  /// In en, this message translates to:
  /// **'Cards · tests · games'**
  String get homeLearnModes;

  /// No description provided for @homeCaptureMode.
  ///
  /// In en, this message translates to:
  /// **'Capture mode'**
  String get homeCaptureMode;

  /// No description provided for @homeLanguagesTile.
  ///
  /// In en, this message translates to:
  /// **'Languages · models'**
  String get homeLanguagesTile;

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @homeMemorizedRatio.
  ///
  /// In en, this message translates to:
  /// **'Memorized {memorized} / {words}'**
  String homeMemorizedRatio(int memorized, int words);

  /// No description provided for @homeTopBook.
  ///
  /// In en, this message translates to:
  /// **'Top wordbook · {name}'**
  String homeTopBook(String name);

  /// No description provided for @vocabMyBooks.
  ///
  /// In en, this message translates to:
  /// **'My wordbooks'**
  String get vocabMyBooks;

  /// No description provided for @vocabMenu.
  ///
  /// In en, this message translates to:
  /// **'Wordbook menu'**
  String get vocabMenu;

  /// No description provided for @vocabTakeTest.
  ///
  /// In en, this message translates to:
  /// **'Take a test'**
  String get vocabTakeTest;

  /// No description provided for @vocabWordsBand.
  ///
  /// In en, this message translates to:
  /// **'Words {count}'**
  String vocabWordsBand(int count);

  /// No description provided for @learnStartWith.
  ///
  /// In en, this message translates to:
  /// **'Start {mode}'**
  String learnStartWith(String mode);

  /// No description provided for @recordStudy.
  ///
  /// In en, this message translates to:
  /// **'Study record'**
  String get recordStudy;

  /// No description provided for @recordTodayRatio.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of today\'s goals'**
  String recordTodayRatio(int percent);

  /// No description provided for @recordLegend.
  ///
  /// In en, this message translates to:
  /// **'Filled by how much of the goals you reached'**
  String get recordLegend;

  /// No description provided for @recordTranslations.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get recordTranslations;

  /// No description provided for @recordPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get recordPrevMonth;

  /// No description provided for @recordNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get recordNextMonth;

  /// No description provided for @recordPickMonth.
  ///
  /// In en, this message translates to:
  /// **'Pick month'**
  String get recordPickMonth;

  /// No description provided for @recordPrevYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get recordPrevYear;

  /// No description provided for @recordNextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get recordNextYear;

  /// No description provided for @goalDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals for {date}'**
  String goalDayTitle(String date);

  /// No description provided for @goalDoneCount.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} done'**
  String goalDoneCount(int done, int total);

  /// No description provided for @goalSettings.
  ///
  /// In en, this message translates to:
  /// **'Goal settings'**
  String get goalSettings;

  /// No description provided for @goalSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Study goals'**
  String get goalSettingsTitle;

  /// No description provided for @goalMemorized.
  ///
  /// In en, this message translates to:
  /// **'Words memorized'**
  String get goalMemorized;

  /// No description provided for @goalMinutes.
  ///
  /// In en, this message translates to:
  /// **'Study time'**
  String get goalMinutes;

  /// No description provided for @goalSessions.
  ///
  /// In en, this message translates to:
  /// **'Study sessions'**
  String get goalSessions;

  /// No description provided for @goalMemorizedHint.
  ///
  /// In en, this message translates to:
  /// **'Counted when you mark a word as memorized'**
  String get goalMemorizedHint;

  /// No description provided for @goalMinutesHint.
  ///
  /// In en, this message translates to:
  /// **'Time spent in the app'**
  String get goalMinutesHint;

  /// No description provided for @goalSessionsHint.
  ///
  /// In en, this message translates to:
  /// **'Finished cards, tests and games'**
  String get goalSessionsHint;

  /// No description provided for @goalValueWords.
  ///
  /// In en, this message translates to:
  /// **'{value} / {target} words'**
  String goalValueWords(int value, int target);

  /// No description provided for @goalValueMinutes.
  ///
  /// In en, this message translates to:
  /// **'{value} / {target} min'**
  String goalValueMinutes(int value, int target);

  /// No description provided for @goalValueSessions.
  ///
  /// In en, this message translates to:
  /// **'{value} / {target}'**
  String goalValueSessions(int value, int target);

  /// No description provided for @goalTargetWords.
  ///
  /// In en, this message translates to:
  /// **'{n} words'**
  String goalTargetWords(int n);

  /// No description provided for @goalTargetMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String goalTargetMinutes(int n);

  /// No description provided for @goalTargetSessions.
  ///
  /// In en, this message translates to:
  /// **'{n} times'**
  String goalTargetSessions(int n);

  /// No description provided for @goalRatio.
  ///
  /// In en, this message translates to:
  /// **'{percent}% done'**
  String goalRatio(int percent);

  /// No description provided for @goalDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get goalDone;

  /// No description provided for @goalDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get goalDaily;

  /// No description provided for @goalOnlyThisDay.
  ///
  /// In en, this message translates to:
  /// **'This day'**
  String get goalOnlyThisDay;

  /// No description provided for @goalAddForDay.
  ///
  /// In en, this message translates to:
  /// **'Add a goal for this day'**
  String get goalAddForDay;

  /// No description provided for @goalAddDaily.
  ///
  /// In en, this message translates to:
  /// **'Add a daily goal'**
  String get goalAddDaily;

  /// No description provided for @goalAutoSection.
  ///
  /// In en, this message translates to:
  /// **'Daily goals · counted automatically'**
  String get goalAutoSection;

  /// No description provided for @goalCustomSection.
  ///
  /// In en, this message translates to:
  /// **'Daily goals · check yourself'**
  String get goalCustomSection;

  /// No description provided for @goalSettingsNote.
  ///
  /// In en, this message translates to:
  /// **'Changes to daily goals apply from today; past records stay. Days with a dot have their own goals.'**
  String get goalSettingsNote;

  /// No description provided for @goalNone.
  ///
  /// In en, this message translates to:
  /// **'No goals yet. Set them in goal settings.'**
  String get goalNone;

  /// No description provided for @goalTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Memorize 15 words'**
  String get goalTitleHint;

  /// No description provided for @goalTargetHintWords.
  ///
  /// In en, this message translates to:
  /// **'Set how many words to memorize per day.'**
  String get goalTargetHintWords;

  /// No description provided for @goalTargetHintTime.
  ///
  /// In en, this message translates to:
  /// **'Set how many minutes to use the app per day.'**
  String get goalTargetHintTime;

  /// No description provided for @goalTargetHintCount.
  ///
  /// In en, this message translates to:
  /// **'Set how many cards, tests or games to finish per day.'**
  String get goalTargetHintCount;

  /// No description provided for @goalHourUnit.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get goalHourUnit;

  /// No description provided for @goalMinuteUnit.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get goalMinuteUnit;

  /// No description provided for @goalTimeWheelHint.
  ///
  /// In en, this message translates to:
  /// **'Spin hours and minutes · minutes step by 5'**
  String get goalTimeWheelHint;

  /// No description provided for @goalTargetHint.
  ///
  /// In en, this message translates to:
  /// **'Choose how much counts as done each day.'**
  String get goalTargetHint;

  /// No description provided for @goalRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove goal'**
  String get goalRemove;

  /// No description provided for @homeGoalToday.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} done today'**
  String homeGoalToday(int done, int total);

  /// No description provided for @homeGoalNone.
  ///
  /// In en, this message translates to:
  /// **'Set a goal'**
  String get homeGoalNone;

  /// No description provided for @homeWrongWords.
  ///
  /// In en, this message translates to:
  /// **'Words to review'**
  String get homeWrongWords;

  /// No description provided for @homeReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get homeReview;

  /// No description provided for @homeWrongCount.
  ///
  /// In en, this message translates to:
  /// **'Missed {n}'**
  String homeWrongCount(int n);

  /// No description provided for @vocabColor.
  ///
  /// In en, this message translates to:
  /// **'Change color'**
  String get vocabColor;

  /// No description provided for @wordbookEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit wordbook'**
  String get wordbookEditTitle;

  /// No description provided for @wordbookFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get wordbookFieldName;

  /// No description provided for @wordbookFieldColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get wordbookFieldColor;

  /// No description provided for @wordbookFieldIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get wordbookFieldIcon;

  /// No description provided for @wordbookSectionTag.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get wordbookSectionTag;

  /// No description provided for @wordbookTagLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get wordbookTagLanguage;

  /// No description provided for @wordbookTagLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Used to filter the wordbook list by language'**
  String get wordbookTagLanguageHint;

  /// No description provided for @wordbookTagNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get wordbookTagNone;

  /// No description provided for @vocabMenuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit wordbook'**
  String get vocabMenuEdit;

  /// No description provided for @vocabMenuSort.
  ///
  /// In en, this message translates to:
  /// **'Sort words'**
  String get vocabMenuSort;

  /// No description provided for @vocabMenuView.
  ///
  /// In en, this message translates to:
  /// **'View mode'**
  String get vocabMenuView;

  /// No description provided for @vocabMenuDeleteBook.
  ///
  /// In en, this message translates to:
  /// **'Delete wordbook'**
  String get vocabMenuDeleteBook;

  /// No description provided for @vocabViewBoth.
  ///
  /// In en, this message translates to:
  /// **'Word and meaning'**
  String get vocabViewBoth;

  /// No description provided for @vocabViewWordOnly.
  ///
  /// In en, this message translates to:
  /// **'Word only'**
  String get vocabViewWordOnly;

  /// No description provided for @vocabViewMeaningOnly.
  ///
  /// In en, this message translates to:
  /// **'Meaning only'**
  String get vocabViewMeaningOnly;

  /// No description provided for @vocabViewHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to every word list. Tap the hidden side to reveal it.'**
  String get vocabViewHint;

  /// No description provided for @vocabSortSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort words'**
  String get vocabSortSheetTitle;

  /// No description provided for @vocabActionDetail.
  ///
  /// In en, this message translates to:
  /// **'View word details'**
  String get vocabActionDetail;

  /// No description provided for @vocabActionMemorize.
  ///
  /// In en, this message translates to:
  /// **'Mark as memorized'**
  String get vocabActionMemorize;

  /// No description provided for @vocabActionUnmemorize.
  ///
  /// In en, this message translates to:
  /// **'Unmark memorized'**
  String get vocabActionUnmemorize;

  /// No description provided for @settingsSectionTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get settingsSectionTranslate;

  /// No description provided for @translateSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation settings'**
  String get translateSettingsTitle;

  /// No description provided for @translateSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Engine · capture · display · auto translate'**
  String get translateSettingsHint;

  /// No description provided for @learnRange.
  ///
  /// In en, this message translates to:
  /// **'Range'**
  String get learnRange;

  /// No description provided for @learnRangeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get learnRangeAll;

  /// No description provided for @learnRangePart.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get learnRangePart;

  /// No description provided for @learnRangeOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} words'**
  String learnRangeOf(int total, int n);

  /// No description provided for @learnRangeCount.
  ///
  /// In en, this message translates to:
  /// **'{n}'**
  String learnRangeCount(int n);

  /// No description provided for @learnWrongBook.
  ///
  /// In en, this message translates to:
  /// **'Wrong answers'**
  String get learnWrongBook;

  /// No description provided for @learnWrongBookHint.
  ///
  /// In en, this message translates to:
  /// **'Only words you got wrong · drops out once memorized'**
  String get learnWrongBookHint;

  /// No description provided for @learnMakeWord.
  ///
  /// In en, this message translates to:
  /// **'Make a word'**
  String get learnMakeWord;

  /// No description provided for @learnMakeWordHint.
  ///
  /// In en, this message translates to:
  /// **'Add a new word'**
  String get learnMakeWordHint;

  /// No description provided for @settingsSheetConfirm.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get settingsSheetConfirm;

  /// No description provided for @captureHintFull.
  ///
  /// In en, this message translates to:
  /// **'Translate the whole screen at once'**
  String get captureHintFull;

  /// No description provided for @captureHintRegion.
  ///
  /// In en, this message translates to:
  /// **'Drag to pick the area to translate'**
  String get captureHintRegion;

  /// No description provided for @captureHintFixed.
  ///
  /// In en, this message translates to:
  /// **'Translate only the saved area'**
  String get captureHintFixed;

  /// No description provided for @displayHintList.
  ///
  /// In en, this message translates to:
  /// **'Show original and translation per block'**
  String get displayHintList;

  /// No description provided for @displayHintParagraph.
  ///
  /// In en, this message translates to:
  /// **'Show as one continuous paragraph'**
  String get displayHintParagraph;

  /// No description provided for @displayHintOverlay.
  ///
  /// In en, this message translates to:
  /// **'Cover the on-screen text with the translation'**
  String get displayHintOverlay;

  /// No description provided for @onboardingIntro4Title.
  ///
  /// In en, this message translates to:
  /// **'Memorize steadily with cards and games'**
  String get onboardingIntro4Title;

  /// No description provided for @onboardingIntro4Highlight.
  ///
  /// In en, this message translates to:
  /// **'steadily'**
  String get onboardingIntro4Highlight;

  /// No description provided for @onboardingIntro4Body.
  ///
  /// In en, this message translates to:
  /// **'Memorize with cards, tests and games, hit your goals and keep a daily streak.'**
  String get onboardingIntro4Body;

  /// No description provided for @onboardingGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a daily study goal'**
  String get onboardingGoalTitle;

  /// No description provided for @onboardingGoalHighlight.
  ///
  /// In en, this message translates to:
  /// **'study goal'**
  String get onboardingGoalHighlight;

  /// No description provided for @onboardingGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on goals that count automatically. You can add goals to check off yourself later.'**
  String get onboardingGoalBody;

  /// No description provided for @onboardingGoalAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto-counted · Recommended'**
  String get onboardingGoalAuto;

  /// No description provided for @onboardingGoalManual.
  ///
  /// In en, this message translates to:
  /// **'Check yourself · Recommended'**
  String get onboardingGoalManual;

  /// No description provided for @onboardingGoalSample.
  ///
  /// In en, this message translates to:
  /// **'Read 5 example sentences'**
  String get onboardingGoalSample;

  /// No description provided for @onboardingGoalLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get onboardingGoalLater;

  /// No description provided for @adLabel.
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get adLabel;

  /// No description provided for @adBanner.
  ///
  /// In en, this message translates to:
  /// **'Banner ad · {size}'**
  String adBanner(String size);

  /// No description provided for @homeWeekRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String homeWeekRange(String from, String to);

  /// No description provided for @homeWeekPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a week'**
  String get homeWeekPick;

  /// No description provided for @homeWeekPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get homeWeekPrev;

  /// No description provided for @homeWeekNext.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get homeWeekNext;

  /// No description provided for @homeWrongEmpty.
  ///
  /// In en, this message translates to:
  /// **'No missed words yet'**
  String get homeWrongEmpty;

  /// No description provided for @adLargeBanner.
  ///
  /// In en, this message translates to:
  /// **'Large banner · {size}'**
  String adLargeBanner(String size);

  /// No description provided for @vocabWordsShort.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String vocabWordsShort(int count);

  /// No description provided for @vocabBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get vocabBuiltIn;

  /// No description provided for @vocabBuiltInEmpty.
  ///
  /// In en, this message translates to:
  /// **'No built-in wordbooks yet'**
  String get vocabBuiltInEmpty;

  /// No description provided for @vocabBuiltInEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'They will show up here when ready'**
  String get vocabBuiltInEmptyHint;

  /// No description provided for @vocabSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get vocabSeeAll;

  /// No description provided for @vocabBuiltInMemorized.
  ///
  /// In en, this message translates to:
  /// **'Memorized {memorized} / {words}'**
  String vocabBuiltInMemorized(int memorized, int words);

  /// No description provided for @vocabNoSample.
  ///
  /// In en, this message translates to:
  /// **'No words yet'**
  String get vocabNoSample;

  /// No description provided for @vocabGroupByBook.
  ///
  /// In en, this message translates to:
  /// **'By wordbook'**
  String get vocabGroupByBook;

  /// No description provided for @vocabMineRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently studied'**
  String get vocabMineRecent;

  /// No description provided for @vocabMineName.
  ///
  /// In en, this message translates to:
  /// **'By name'**
  String get vocabMineName;

  /// No description provided for @vocabMineCount.
  ///
  /// In en, this message translates to:
  /// **'Most words'**
  String get vocabMineCount;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search words and wordbooks'**
  String get searchHint;

  /// No description provided for @searchLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages · {count} by popularity'**
  String searchLanguages(int count);

  /// No description provided for @searchAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchAll;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get searchClearAll;

  /// No description provided for @searchRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recent searches'**
  String get searchRecentEmpty;

  /// No description provided for @searchBooksBand.
  ///
  /// In en, this message translates to:
  /// **'Wordbooks {count}'**
  String searchBooksBand(int count);

  /// No description provided for @searchWordsBand.
  ///
  /// In en, this message translates to:
  /// **'Words {count}'**
  String searchWordsBand(int count);

  /// No description provided for @searchRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get searchRemove;

  /// No description provided for @vocabModeWordOnly.
  ///
  /// In en, this message translates to:
  /// **'Words only'**
  String get vocabModeWordOnly;

  /// No description provided for @vocabModeMeaningOnly.
  ///
  /// In en, this message translates to:
  /// **'Meanings only'**
  String get vocabModeMeaningOnly;

  /// No description provided for @sourceAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto detect'**
  String get sourceAuto;

  /// No description provided for @pairSource.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get pairSource;

  /// No description provided for @pairTarget.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get pairTarget;

  /// No description provided for @pairSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap languages'**
  String get pairSwap;

  /// No description provided for @seeDetail.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get seeDetail;

  /// No description provided for @settingsGoalCount.
  ///
  /// In en, this message translates to:
  /// **'{count} goals'**
  String settingsGoalCount(int count);

  /// No description provided for @settingsWordAlarm.
  ///
  /// In en, this message translates to:
  /// **'Word of the day reminder'**
  String get settingsWordAlarm;

  /// No description provided for @settingsWordView.
  ///
  /// In en, this message translates to:
  /// **'Word display'**
  String get settingsWordView;

  /// No description provided for @settingsSectionData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsSectionData;

  /// No description provided for @settingsSaveHistory.
  ///
  /// In en, this message translates to:
  /// **'Save history'**
  String get settingsSaveHistory;

  /// No description provided for @cacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Cache'**
  String get cacheTitle;

  /// No description provided for @cacheHeadline.
  ///
  /// In en, this message translates to:
  /// **'Translation cache'**
  String get cacheHeadline;

  /// No description provided for @cacheBody.
  ///
  /// In en, this message translates to:
  /// **'Saves time when the same text is translated again.'**
  String get cacheBody;

  /// No description provided for @cacheUsage.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get cacheUsage;

  /// No description provided for @cacheCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current size'**
  String get cacheCurrent;

  /// No description provided for @cacheLimit.
  ///
  /// In en, this message translates to:
  /// **'Size limit'**
  String get cacheLimit;

  /// No description provided for @cacheAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto cleanup'**
  String get cacheAuto;

  /// No description provided for @cacheAutoTrim.
  ///
  /// In en, this message translates to:
  /// **'Delete oldest when over the limit'**
  String get cacheAutoTrim;

  /// No description provided for @cacheClear.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get cacheClear;

  /// No description provided for @cacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get cacheCleared;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupTitle;

  /// No description provided for @backupSection.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupSection;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export to file'**
  String get backupExport;

  /// No description provided for @backupExportHint.
  ///
  /// In en, this message translates to:
  /// **'Wordbooks · study records · settings'**
  String get backupExportHint;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Import from file'**
  String get backupImport;

  /// No description provided for @backupImportHint.
  ///
  /// In en, this message translates to:
  /// **'Restore from an exported file'**
  String get backupImportHint;

  /// No description provided for @backupKeyNote.
  ///
  /// In en, this message translates to:
  /// **'API keys are not included in backups.'**
  String get backupKeyNote;

  /// No description provided for @notReady.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get notReady;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Translate the text on your screen.'**
  String get aboutTagline;

  /// No description provided for @aboutSectionLegal.
  ///
  /// In en, this message translates to:
  /// **'Terms & licenses'**
  String get aboutSectionLegal;

  /// No description provided for @aboutTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get aboutTerms;

  /// No description provided for @aboutGemmaTerms.
  ///
  /// In en, this message translates to:
  /// **'Gemma terms of use'**
  String get aboutGemmaTerms;

  /// No description provided for @quickLanguagesNote.
  ///
  /// In en, this message translates to:
  /// **'Shown first in the floating button menu and the language menus. Add from downloaded languages, up to {max}.'**
  String quickLanguagesNote(int max);

  /// No description provided for @quickRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get quickRemove;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Add language'**
  String get quickAdd;

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add quick languages'**
  String get quickAddTitle;

  /// No description provided for @quickAddHint.
  ///
  /// In en, this message translates to:
  /// **'Choose from downloaded languages. To use another language, download it first.'**
  String get quickAddHint;

  /// No description provided for @quickAddEmpty.
  ///
  /// In en, this message translates to:
  /// **'No downloaded languages to add. Download one first.'**
  String get quickAddEmpty;

  /// No description provided for @quickAddConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add {count}'**
  String quickAddConfirm(int count);

  /// No description provided for @countItems.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String countItems(int count);

  /// No description provided for @modelsBase.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get modelsBase;

  /// No description provided for @modelsBaseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Default language'**
  String get modelsBaseLanguage;

  /// No description provided for @modelsSizeShort.
  ///
  /// In en, this message translates to:
  /// **'{size}MB'**
  String modelsSizeShort(int size);

  /// No description provided for @modelsTotal.
  ///
  /// In en, this message translates to:
  /// **'Downloaded languages: {size}MB'**
  String modelsTotal(int size);

  /// No description provided for @modelsDownloadFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get modelsDownloadFailedShort;

  /// No description provided for @enginePickTitle.
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get enginePickTitle;

  /// No description provided for @enginePickHint.
  ///
  /// In en, this message translates to:
  /// **'Engines are tried from the top; if one fails the next takes over. Drag to reorder, and turn off any AI you don’t want.'**
  String get enginePickHint;

  /// No description provided for @enginePriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get enginePriority;

  /// No description provided for @engineAlways.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get engineAlways;

  /// No description provided for @engineMlKitShort.
  ///
  /// In en, this message translates to:
  /// **'Default · free · offline'**
  String get engineMlKitShort;

  /// No description provided for @engineInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get engineInUse;

  /// No description provided for @engineReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get engineReady;

  /// No description provided for @engineOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get engineOff;

  /// No description provided for @engineNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get engineNotDownloaded;

  /// No description provided for @engineKeyNeeded.
  ///
  /// In en, this message translates to:
  /// **'Key needed'**
  String get engineKeyNeeded;

  /// No description provided for @enginePrivateAi.
  ///
  /// In en, this message translates to:
  /// **'Translation AI'**
  String get enginePrivateAi;

  /// No description provided for @enginePrivateAiHint.
  ///
  /// In en, this message translates to:
  /// **'Fast on-device translation'**
  String get enginePrivateAiHint;

  /// No description provided for @externalKeysTitle.
  ///
  /// In en, this message translates to:
  /// **'External AI keys'**
  String get externalKeysTitle;

  /// No description provided for @externalKeysHint.
  ///
  /// In en, this message translates to:
  /// **'Gemini · Groq · age check'**
  String get externalKeysHint;

  /// No description provided for @vocabViewBothShort.
  ///
  /// In en, this message translates to:
  /// **'Word + meaning'**
  String get vocabViewBothShort;

  /// No description provided for @vocabViewBothHint.
  ///
  /// In en, this message translates to:
  /// **'Show both in one row'**
  String get vocabViewBothHint;

  /// No description provided for @vocabViewWordOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Meaning is hidden. Tap to check'**
  String get vocabViewWordOnlyHint;

  /// No description provided for @vocabViewMeaningOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Word is hidden. Tap to check'**
  String get vocabViewMeaningOnlyHint;

  /// No description provided for @vocabSortSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Applies to every word list. Accuracy comes from tests and games; unsolved words go last.'**
  String get vocabSortSheetHint;

  /// No description provided for @vocabMeaningsBand.
  ///
  /// In en, this message translates to:
  /// **'Meanings {count}'**
  String vocabMeaningsBand(int count);

  /// No description provided for @vocabStudyingShort.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get vocabStudyingShort;

  /// No description provided for @vocabProgressSolved.
  ///
  /// In en, this message translates to:
  /// **'{status} · {correct} of {attempt} correct'**
  String vocabProgressSolved(String status, int attempt, int correct);

  /// No description provided for @vocabProgressUnsolved.
  ///
  /// In en, this message translates to:
  /// **'{status} · Not tested yet'**
  String vocabProgressUnsolved(String status);

  /// No description provided for @vocabSourceFrom.
  ///
  /// In en, this message translates to:
  /// **'Translated · {app}'**
  String vocabSourceFrom(String app);

  /// No description provided for @vocabAddBook.
  ///
  /// In en, this message translates to:
  /// **'Add to wordbook'**
  String get vocabAddBook;

  /// No description provided for @vocabKeepOneBook.
  ///
  /// In en, this message translates to:
  /// **'A word must stay in at least one wordbook'**
  String get vocabKeepOneBook;

  /// No description provided for @aiAgeBand.
  ///
  /// In en, this message translates to:
  /// **'Age check'**
  String get aiAgeBand;

  /// No description provided for @aiAgeRow.
  ///
  /// In en, this message translates to:
  /// **'I\'m 18 or older'**
  String get aiAgeRow;

  /// No description provided for @aiAgeRowSub.
  ///
  /// In en, this message translates to:
  /// **'Required by the Gemini · Groq terms'**
  String get aiAgeRowSub;

  /// No description provided for @apiKeyRow.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get apiKeyRow;

  /// No description provided for @apiKeyNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get apiKeyNone;

  /// No description provided for @apiKeySet.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get apiKeySet;

  /// No description provided for @apiKeyFootnote.
  ///
  /// In en, this message translates to:
  /// **'Keys are encrypted and stored only on this device. They are never sent to our servers.'**
  String get apiKeyFootnote;

  /// No description provided for @aiAgeNeeded.
  ///
  /// In en, this message translates to:
  /// **'Turn on the age check first'**
  String get aiAgeNeeded;

  /// No description provided for @aiAdvancedBand.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get aiAdvancedBand;

  /// No description provided for @aiAdvancedRow.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get aiAdvancedRow;

  /// No description provided for @aiAdvancedRowSub.
  ///
  /// In en, this message translates to:
  /// **'Tone · glossary · key PIN'**
  String get aiAdvancedRowSub;

  /// No description provided for @apiKeySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'{brand} API key'**
  String apiKeySheetTitle(String brand);

  /// No description provided for @apiKeySheetHintGemini.
  ///
  /// In en, this message translates to:
  /// **'Paste a key from Google AI Studio. Text to translate is sent to Google.'**
  String get apiKeySheetHintGemini;

  /// No description provided for @apiKeySheetHintGroq.
  ///
  /// In en, this message translates to:
  /// **'Paste a key from the Groq Console. Text to translate is sent to Groq.'**
  String get apiKeySheetHintGroq;

  /// No description provided for @apiKeyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete key'**
  String get apiKeyDelete;

  /// No description provided for @apiKeyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the {brand} API key?'**
  String apiKeyDeleteTitle(String brand);

  /// No description provided for @apiKeyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The key stored on this device is erased. Enter it again to use {brand}.'**
  String apiKeyDeleteBody(String brand);

  /// No description provided for @apiKeySavedTested.
  ///
  /// In en, this message translates to:
  /// **'Key saved and verified'**
  String get apiKeySavedTested;

  /// No description provided for @apiKeySavedUntested.
  ///
  /// In en, this message translates to:
  /// **'Key saved, but the check failed: {reason}'**
  String apiKeySavedUntested(String reason);

  /// No description provided for @gemmaHeading.
  ///
  /// In en, this message translates to:
  /// **'ScreEn Translation AI'**
  String get gemmaHeading;

  /// No description provided for @gemmaTagline.
  ///
  /// In en, this message translates to:
  /// **'An on-device model tuned for game and UI text.'**
  String get gemmaTagline;

  /// No description provided for @gemmaBadgeNone.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get gemmaBadgeNone;

  /// No description provided for @gemmaBadgeLoading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get gemmaBadgeLoading;

  /// No description provided for @gemmaBadgeReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get gemmaBadgeReady;

  /// No description provided for @gemmaBadgeInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get gemmaBadgeInUse;

  /// No description provided for @gemmaDeviceBand.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get gemmaDeviceBand;

  /// No description provided for @gemmaRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended model'**
  String get gemmaRecommended;

  /// No description provided for @gemmaRamBasis.
  ///
  /// In en, this message translates to:
  /// **'Based on {gb}GB RAM'**
  String gemmaRamBasis(String gb);

  /// No description provided for @gemmaTierStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get gemmaTierStandard;

  /// No description provided for @gemmaTierUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not enough RAM'**
  String get gemmaTierUnsupported;

  /// No description provided for @gemmaSizeRow.
  ///
  /// In en, this message translates to:
  /// **'Model size'**
  String get gemmaSizeRow;

  /// No description provided for @gemmaAbout.
  ///
  /// In en, this message translates to:
  /// **'About {size}'**
  String gemmaAbout(String size);

  /// No description provided for @gemmaFreeRow.
  ///
  /// In en, this message translates to:
  /// **'Free storage'**
  String get gemmaFreeRow;

  /// No description provided for @gemmaDownloadBand.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get gemmaDownloadBand;

  /// No description provided for @gemmaWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Download on Wi-Fi only'**
  String get gemmaWifiOnly;

  /// No description provided for @gemmaDownloadButton.
  ///
  /// In en, this message translates to:
  /// **'Download model · about {size}'**
  String gemmaDownloadButton(String size);

  /// No description provided for @gemmaProgressRow.
  ///
  /// In en, this message translates to:
  /// **'Downloading model'**
  String get gemmaProgressRow;

  /// No description provided for @gemmaModelBand.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get gemmaModelBand;

  /// No description provided for @gemmaVersionRow.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get gemmaVersionRow;

  /// No description provided for @gemmaVersionValue.
  ///
  /// In en, this message translates to:
  /// **'Gemma 3 1B · Standard'**
  String get gemmaVersionValue;

  /// No description provided for @gemmaUsedRow.
  ///
  /// In en, this message translates to:
  /// **'Space used'**
  String get gemmaUsedRow;

  /// No description provided for @gemmaUpdateRow.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get gemmaUpdateRow;

  /// No description provided for @gemmaUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get gemmaUpToDate;

  /// No description provided for @gemmaManageBand.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get gemmaManageBand;

  /// No description provided for @gemmaDeleteRow.
  ///
  /// In en, this message translates to:
  /// **'Delete model'**
  String get gemmaDeleteRow;

  /// No description provided for @gemmaDeleteRowSub.
  ///
  /// In en, this message translates to:
  /// **'You can download it again later'**
  String get gemmaDeleteRowSub;

  /// No description provided for @learnStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Start studying'**
  String get learnStartTitle;

  /// No description provided for @learnBooksHeader.
  ///
  /// In en, this message translates to:
  /// **'Wordbooks'**
  String get learnBooksHeader;

  /// No description provided for @learnBooksSummary.
  ///
  /// In en, this message translates to:
  /// **'· {books} books · {words} words'**
  String learnBooksSummary(int books, int words);

  /// No description provided for @learnChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get learnChange;

  /// No description provided for @learnPickSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose wordbooks'**
  String get learnPickSheetTitle;

  /// No description provided for @learnSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get learnSelectAll;

  /// No description provided for @learnAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get learnAuto;

  /// No description provided for @learnWordsUnit.
  ///
  /// In en, this message translates to:
  /// **'words'**
  String get learnWordsUnit;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get resultTitle;

  /// No description provided for @resultPerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect!'**
  String get resultPerfect;

  /// No description provided for @resultGood.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get resultGood;

  /// No description provided for @resultKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Give it another go'**
  String get resultKeepGoing;

  /// No description provided for @resultStreak.
  ///
  /// In en, this message translates to:
  /// **'Day {days} in a row'**
  String resultStreak(int days);

  /// No description provided for @resultCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct {count}'**
  String resultCorrect(int count);

  /// No description provided for @resultWrong.
  ///
  /// In en, this message translates to:
  /// **'Missed {count}'**
  String resultWrong(int count);

  /// No description provided for @resultMemorizeAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all memorized'**
  String get resultMemorizeAll;

  /// No description provided for @resultMemorized.
  ///
  /// In en, this message translates to:
  /// **'Memorized'**
  String get resultMemorized;

  /// No description provided for @cardsFlipBackHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to flip back'**
  String get cardsFlipBackHint;

  /// No description provided for @cardsKnownLabel.
  ///
  /// In en, this message translates to:
  /// **'Memorized'**
  String get cardsKnownLabel;

  /// No description provided for @cardsSpeak.
  ///
  /// In en, this message translates to:
  /// **'Play pronunciation'**
  String get cardsSpeak;

  /// No description provided for @testCorrectLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get testCorrectLabel;

  /// No description provided for @testPickAnswer.
  ///
  /// In en, this message translates to:
  /// **'Pick the answer'**
  String get testPickAnswer;

  /// No description provided for @testChoiceCorrect.
  ///
  /// In en, this message translates to:
  /// **'{text} · Correct'**
  String testChoiceCorrect(String text);

  /// No description provided for @testLetterHint.
  ///
  /// In en, this message translates to:
  /// **'{count} letters · starts with {first}'**
  String testLetterHint(int count, String first);

  /// No description provided for @testSkip.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know'**
  String get testSkip;

  /// No description provided for @gameMatchBand.
  ///
  /// In en, this message translates to:
  /// **'Drag from word to meaning'**
  String get gameMatchBand;

  /// No description provided for @gameRemaining.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get gameRemaining;

  /// No description provided for @gameScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get gameScoreLabel;

  /// No description provided for @gameFloor.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get gameFloor;

  /// No description provided for @assemblePrompt.
  ///
  /// In en, this message translates to:
  /// **'Complete the word'**
  String get assemblePrompt;

  /// No description provided for @assemblePick.
  ///
  /// In en, this message translates to:
  /// **'Pick pieces'**
  String get assemblePick;

  /// No description provided for @assembleTrap.
  ///
  /// In en, this message translates to:
  /// **'Some pieces are traps'**
  String get assembleTrap;

  /// No description provided for @goalRemainWords.
  ///
  /// In en, this message translates to:
  /// **'{n} words left'**
  String goalRemainWords(int n);

  /// No description provided for @goalRemainMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min left'**
  String goalRemainMinutes(int n);

  /// No description provided for @goalRemainSessions.
  ///
  /// In en, this message translates to:
  /// **'{n} left'**
  String goalRemainSessions(int n);

  /// No description provided for @goalDayOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'{date} · this day only'**
  String goalDayOnlyTitle(String date);

  /// No description provided for @goalAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get goalAddTitle;

  /// No description provided for @goalAddHintDaily.
  ///
  /// In en, this message translates to:
  /// **'Write what you want to do each day.'**
  String get goalAddHintDaily;

  /// No description provided for @goalAddHintDay.
  ///
  /// In en, this message translates to:
  /// **'Write what you want to do on this day.'**
  String get goalAddHintDay;

  /// No description provided for @goalAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get goalAdd;

  /// No description provided for @recordTotal.
  ///
  /// In en, this message translates to:
  /// **'{n} total'**
  String recordTotal(int n);

  /// No description provided for @historyPauseSave.
  ///
  /// In en, this message translates to:
  /// **'Pause saving history'**
  String get historyPauseSave;

  /// No description provided for @historyResumeSave.
  ///
  /// In en, this message translates to:
  /// **'Resume saving history'**
  String get historyResumeSave;

  /// No description provided for @historyClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all translation history?'**
  String get historyClearTitle;

  /// No description provided for @historyClearBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get historyClearBody;

  /// No description provided for @historyDayToday.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String historyDayToday(String date);

  /// No description provided for @historyDayYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday · {date}'**
  String historyDayYesterday(String date);

  /// No description provided for @goalMemorizedToday.
  ///
  /// In en, this message translates to:
  /// **'Words memorized today'**
  String get goalMemorizedToday;

  /// No description provided for @onboardingArtLangs.
  ///
  /// In en, this message translates to:
  /// **'English → Korean'**
  String get onboardingArtLangs;

  /// No description provided for @onboardingArtTranslated.
  ///
  /// In en, this message translates to:
  /// **'Where is the nearest station?'**
  String get onboardingArtTranslated;

  /// No description provided for @onboardingArtDrag.
  ///
  /// In en, this message translates to:
  /// **'Drag'**
  String get onboardingArtDrag;

  /// No description provided for @onboardingArtFull.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get onboardingArtFull;

  /// No description provided for @onboardingArtWordHint.
  ///
  /// In en, this message translates to:
  /// **'verb'**
  String get onboardingArtWordHint;

  /// No description provided for @onboardingSessionsHint.
  ///
  /// In en, this message translates to:
  /// **'Cards, tests and games finished'**
  String get onboardingSessionsHint;

  /// No description provided for @onboardingMemorizedHint.
  ///
  /// In en, this message translates to:
  /// **'Counted when marked memorized'**
  String get onboardingMemorizedHint;

  /// No description provided for @onboardingLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Translate into'**
  String get onboardingLanguageSection;

  /// No description provided for @permissionCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen capture'**
  String get permissionCaptureTitle;

  /// No description provided for @permissionCaptureBody.
  ///
  /// In en, this message translates to:
  /// **'Android asks each time you translate'**
  String get permissionCaptureBody;

  /// No description provided for @permissionCaptureAction.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get permissionCaptureAction;

  /// No description provided for @permissionNote.
  ///
  /// In en, this message translates to:
  /// **'You allow screen capture in the Android dialog when translation starts. Accessibility permission is not used.'**
  String get permissionNote;

  /// No description provided for @onboardingSource.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get onboardingSource;

  /// No description provided for @onboardingTarget.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get onboardingTarget;

  /// No description provided for @captureModeRegionLong.
  ///
  /// In en, this message translates to:
  /// **'Drag to select'**
  String get captureModeRegionLong;

  /// No description provided for @secondsAfter.
  ///
  /// In en, this message translates to:
  /// **'After {value}s'**
  String secondsAfter(String value);

  /// No description provided for @secondsLater.
  ///
  /// In en, this message translates to:
  /// **'After {value}s'**
  String secondsLater(String value);

  /// No description provided for @settingsShowDelayInstantHint.
  ///
  /// In en, this message translates to:
  /// **'As soon as the screen changes'**
  String get settingsShowDelayInstantHint;

  /// No description provided for @settingsShowDelayHint.
  ///
  /// In en, this message translates to:
  /// **'{value}s after you stop'**
  String settingsShowDelayHint(String value);

  /// No description provided for @settingsCloseManualHint.
  ///
  /// In en, this message translates to:
  /// **'Blocks the screen until you close it'**
  String get settingsCloseManualHint;

  /// No description provided for @homeWeekPickHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a date to show that week'**
  String get homeWeekPickHint;

  /// No description provided for @vocabAddSentence.
  ///
  /// In en, this message translates to:
  /// **'Add example'**
  String get vocabAddSentence;

  /// No description provided for @vocabRemoveSentence.
  ///
  /// In en, this message translates to:
  /// **'Remove example'**
  String get vocabRemoveSentence;

  /// No description provided for @contactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactTitle;

  /// No description provided for @contactType.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get contactType;

  /// No description provided for @contactTypeBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get contactTypeBug;

  /// No description provided for @contactTypeQuality.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get contactTypeQuality;

  /// No description provided for @contactTypeIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get contactTypeIdea;

  /// No description provided for @contactTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get contactTypeOther;

  /// No description provided for @contactMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get contactMessage;

  /// No description provided for @contactHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us what went wrong.'**
  String get contactHint;

  /// No description provided for @contactAttachBand.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get contactAttachBand;

  /// No description provided for @contactDeviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Device info'**
  String get contactDeviceInfo;

  /// No description provided for @contactDeviceInfoSub.
  ///
  /// In en, this message translates to:
  /// **'App version · Android version · model'**
  String get contactDeviceInfoSub;

  /// No description provided for @contactShots.
  ///
  /// In en, this message translates to:
  /// **'Screenshots'**
  String get contactShots;

  /// No description provided for @contactShotsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get contactShotsAdd;

  /// No description provided for @contactShotsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove screenshots'**
  String get contactShotsRemove;

  /// No description provided for @contactSendHint.
  ///
  /// In en, this message translates to:
  /// **'Your mail app opens. Press send there to deliver it.'**
  String get contactSendHint;

  /// No description provided for @contactSend.
  ///
  /// In en, this message translates to:
  /// **'Send by email'**
  String get contactSend;

  /// No description provided for @contactNoMailApp.
  ///
  /// In en, this message translates to:
  /// **'No mail app found.'**
  String get contactNoMailApp;

  /// No description provided for @contactReplyTo.
  ///
  /// In en, this message translates to:
  /// **'Reply email (optional)'**
  String get contactReplyTo;

  /// No description provided for @contactReplyToHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get contactReplyToHint;

  /// No description provided for @contactReplyToInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the email address.'**
  String get contactReplyToInvalid;

  /// No description provided for @contactSendOnline.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get contactSendOnline;

  /// No description provided for @contactSendOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'Sent from the app. If that fails, your mail app opens.'**
  String get contactSendOnlineHint;

  /// No description provided for @contactSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get contactSending;

  /// No description provided for @contactSent.
  ///
  /// In en, this message translates to:
  /// **'Inquiry sent.'**
  String get contactSent;

  /// No description provided for @contactFailedOpenedMail.
  ///
  /// In en, this message translates to:
  /// **'Sending failed. Opened your mail app.'**
  String get contactFailedOpenedMail;

  /// No description provided for @contactLimited.
  ///
  /// In en, this message translates to:
  /// **'You reached today\'s limit.'**
  String get contactLimited;

  /// No description provided for @contactOpenMail.
  ///
  /// In en, this message translates to:
  /// **'Mail app'**
  String get contactOpenMail;

  /// No description provided for @contactPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Send delivers your text, attached images, reply email and device info (if on) to the developer through a Google Apps Script server, and they are kept in the developer’s mailbox. Check your images for personal information.'**
  String get contactPrivacy;

  /// No description provided for @contactCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get contactCopyAddress;

  /// No description provided for @contactAddressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied.'**
  String get contactAddressCopied;

  /// No description provided for @contactShotsSub.
  ///
  /// In en, this message translates to:
  /// **'Optional · up to {max}'**
  String contactShotsSub(int max);

  /// No description provided for @contactShotsCount.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max}'**
  String contactShotsCount(int count, int max);

  /// No description provided for @contactCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / {max}'**
  String contactCount(int count, int max);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
