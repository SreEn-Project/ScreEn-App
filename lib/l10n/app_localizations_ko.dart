// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '화면 번역';

  @override
  String get commonNext => '다음';

  @override
  String get commonSkip => '건너뛰기';

  @override
  String get commonDone => '완료';

  @override
  String get commonOpenSettings => '설정 열기';

  @override
  String get commonAllowed => '허용됨';

  @override
  String get commonNotAllowed => '허용 필요';

  @override
  String get onboardingStart => '시작하기';

  @override
  String get onboardingIntro1Title => '화면의 글자를\n바로 번역해요';

  @override
  String get onboardingIntro1Highlight => '바로 번역';

  @override
  String get onboardingIntro1Body => '다른 앱 위에서 영역을 고르면 그 자리에서 번역 결과를 보여줘요.';

  @override
  String get onboardingIntro2Title => '번역할 곳만\n골라서 번역해요';

  @override
  String get onboardingIntro2Highlight => '골라서';

  @override
  String get onboardingIntro2Body => '끌어서 영역을 고르거나, 화면 전체를 한 번에 번역할 수 있어요.';

  @override
  String get onboardingIntro3Title => '모르는 단어는\n단어장에 담아요';

  @override
  String get onboardingIntro3Highlight => '단어장';

  @override
  String get onboardingIntro3Body => '번역한 단어를 단어장에 저장하고, 뜻과 예문을 함께 모아 둘 수 있어요.';

  @override
  String get onboardingLanguageTitle => '어떤 언어로\n번역할까요?';

  @override
  String get onboardingLanguageHighlight => '번역';

  @override
  String get onboardingLanguageBody => '나중에 설정에서 바꿀 수 있어요.';

  @override
  String get languageSearchHint => '언어 검색';

  @override
  String get languageOcrUnsupported => '원문 인식 불가';

  @override
  String get languageEmpty => '찾는 언어가 없어요';

  @override
  String get languagePickerTitle => '대상 언어';

  @override
  String get permissionTitle => '번역을 위해\n권한이 필요해요';

  @override
  String get permissionHighlight => '권한';

  @override
  String get permissionBody => '번역 중에만 쓰고, 화면 내용은 기기 밖으로 보내지 않아요.';

  @override
  String get permissionOverlayTitle => '다른 앱 위에 표시';

  @override
  String get permissionOverlayBody => '번역 결과를 앱 위에 띄워요 (필수)';

  @override
  String get permissionNotificationTitle => '알림';

  @override
  String get permissionNotificationBody => '번역 서비스가 실행 중임을 알려요';

  @override
  String get permissionAllow => '허용';

  @override
  String get permissionContinue => '다음';

  @override
  String get permissionPending => '다른 앱 위에 표시를 허용하면 계속할 수 있어요';

  @override
  String get homeGreeting => '안녕하세요';

  @override
  String get homeHeadline => '어떤 화면이든\n번역해 드려요';

  @override
  String get homeHeadlineHighlight => '번역';

  @override
  String get homeNotifications => '알림';

  @override
  String get homeSettings => '설정';

  @override
  String get homeServiceStopped => '번역 서비스가 꺼져 있어요';

  @override
  String get homeServiceRunning => '번역 서비스가 켜져 있어요';

  @override
  String get homeServiceHint => '시작하면 다른 앱 위에 번역 버튼이 떠요';

  @override
  String get homeServiceRunningHint => '다른 앱에서 번역 버튼을 눌러 보세요';

  @override
  String get homeStart => '번역 시작';

  @override
  String get homeStop => '번역 중지';

  @override
  String get homeStatusOff => '꺼짐';

  @override
  String get homeStatusOn => '실행 중';

  @override
  String get homeStarting => '동의 창 다시 열기';

  @override
  String get homeStatusStarting => '동의 대기';

  @override
  String get homeStatusError => '오류';

  @override
  String get homeServiceStartingHint => '화면 녹화 · 전송 동의 창에서 \"시작\"을 눌러 주세요';

  @override
  String get homeServiceErrorHint => '시작하지 못했어요. 다시 눌러 주세요';

  @override
  String get homePermissionsNeeded => '권한을 허용해야 시작할 수 있어요';

  @override
  String get homeSourceAuto => '자동 감지';

  @override
  String get homeSectionSetup => '번역 설정';

  @override
  String get homeTargetLanguage => '대상 언어';

  @override
  String get homeModels => '언어 모델';

  @override
  String homeModelsReady(int count) {
    return '$count개 준비됨';
  }

  @override
  String homeModelsDownloading(int count) {
    return '$count개 받는 중';
  }

  @override
  String get homeEngine => '번역 엔진';

  @override
  String get homeAreaHint => '번역 영역은 떠 있는 버튼을 길게 눌러 바꿀 수 있어요';

  @override
  String get navHome => '홈';

  @override
  String get navLanguages => '언어';

  @override
  String get navSettings => '설정';

  @override
  String get languagesTitle => '언어';

  @override
  String get languagesSectionTarget => '번역할 언어';

  @override
  String get languagesSectionDownload => '다운로드';

  @override
  String get homeRecent => '최근 기록';

  @override
  String get homeRecentSeeAll => '전체 보기';

  @override
  String get homeRecentFilterAll => '전체';

  @override
  String get homeRecentFilterToday => '오늘';

  @override
  String get homeRecentFilterWeek => '이번 주';

  @override
  String get homeRecentEmpty => '아직 번역 기록이 없어요';

  @override
  String get historyTitle => '번역 기록';

  @override
  String get historySearchHint => '원문 · 번역 검색';

  @override
  String get historyNoResult => '찾는 기록이 없어요';

  @override
  String get historyDelete => '삭제';

  @override
  String get historyClearAll => '전체 삭제';

  @override
  String get historyClearConfirm => '정말 삭제';

  @override
  String get historyDetailTranslated => '번역';

  @override
  String get historyDetailOriginal => '원문';

  @override
  String get historyCopy => '복사';

  @override
  String get historyCopied => '복사됨';

  @override
  String get captureModeFull => '전체 화면';

  @override
  String get captureModeRegion => '드래그';

  @override
  String get captureModeFixed => '고정 영역';

  @override
  String get engineMlKit => '기기 내 번역';

  @override
  String get engineMlKitDetail => 'ML Kit · 오프라인 · 무료';

  @override
  String get engineGemini => '내 Gemini 키';

  @override
  String get engineGeminiDetail => '더 자연스러운 AI 번역 · API 키 필요';

  @override
  String get engineGroq => '내 Groq 키';

  @override
  String get engineGroqDetail => '빠른 AI 번역(Llama) · API 키 필요';

  @override
  String get engineNeedsKey => 'API 키를 등록해야 쓸 수 있어요';

  @override
  String get engineNeedsAge => 'AI 번역 설정에서 만 18세 확인이 필요해요';

  @override
  String get aiOrderTitle => '1순위 엔진';

  @override
  String get aiOrderDetail =>
      '1순위가 한도 초과나 오류로 안 되면 다른 AI 엔진으로, 그것도 안 되면 ML Kit으로 넘어가요';

  @override
  String get aiOrderNone => '선택 안 함';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsSectionTranslation => '번역';

  @override
  String get settingsTargetLanguage => '대상 언어';

  @override
  String get settingsLanguageModels => '언어 모델 관리';

  @override
  String get settingsLanguageModelsDetail => '기기 내 번역에 쓰는 언어 파일';

  @override
  String get settingsSectionEngine => '번역 엔진';

  @override
  String get settingsAiSetup => 'AI 번역 설정';

  @override
  String get settingsAiSetupDetail => 'Gemini · Groq API 키 등록';

  @override
  String get apiKeyTitle => '외부 AI 키';

  @override
  String get apiKeyHint => 'Gemini API 키를 붙여 넣으세요';

  @override
  String get apiKeyIntro =>
      'Google AI Studio에서 본인 키를 발급받아 여기에 붙여 넣으세요. 키는 암호화되어 이 기기에만 저장돼요. 번역할 글자는 구글로 보내지고, 실패하면 ML Kit으로 대신 번역해요.';

  @override
  String get apiKeySave => '키 저장';

  @override
  String get apiKeyRemove => '키 삭제';

  @override
  String get apiKeyRegistered => '키가 등록돼 있어요';

  @override
  String get apiKeySavedToast => '키를 저장했어요';

  @override
  String get apiKeyRemovedToast => '키를 삭제했어요';

  @override
  String get apiKeyShow => '보기';

  @override
  String get apiKeyHide => '숨기기';

  @override
  String get apiKeyTest => '키 테스트';

  @override
  String get apiKeyTestOk => '키가 정상이에요';

  @override
  String apiKeyTestFailed(String reason) {
    return '실패: $reason';
  }

  @override
  String get apiKeyHintGroq => 'Groq API 키(gsk_...)를 붙여 넣으세요';

  @override
  String get apiKeyIntroGroq =>
      'Groq Console에서 본인 키를 발급받아 여기에 붙여 넣으세요. 키는 암호화되어 이 기기에만 저장돼요. 번역할 글자는 Groq로 보내지고, 실패하면 ML Kit으로 대신 번역해요.';

  @override
  String get apiKeyGetGroq => 'Groq Console에서 키 발급받기';

  @override
  String get apiKeyGet => 'Google AI Studio에서 키 발급받기';

  @override
  String get apiKeyPinTitle => '키 잠금 PIN';

  @override
  String get apiKeyPinDetail => '키를 보거나 고치거나 지울 때 4자리 PIN을 물어요';

  @override
  String get apiKeyPinChange => 'PIN 변경';

  @override
  String get apiKeyLockedTitle => 'API 키가 잠겨 있어요';

  @override
  String get apiKeyLockedBody => 'PIN을 입력하면 키를 보고 고칠 수 있어요.';

  @override
  String get apiKeyUnlock => 'PIN 입력';

  @override
  String get apiKeyPinForgot => 'PIN을 잊었어요';

  @override
  String get pinEnterTitle => 'PIN 입력';

  @override
  String get pinEnterBody => '4자리 숫자를 입력하세요.';

  @override
  String get pinCurrentTitle => '현재 PIN';

  @override
  String get pinNewTitle => '새 PIN 만들기';

  @override
  String get pinNewBody => '키를 잠글 4자리 숫자예요.';

  @override
  String get pinConfirmTitle => 'PIN 한 번 더';

  @override
  String get pinWrong => 'PIN이 달라요';

  @override
  String get pinMismatch => '처음 입력한 PIN과 달라요';

  @override
  String get pinResetTitle => '키를 지우고 초기화할까요?';

  @override
  String get pinResetBody =>
      'PIN을 잊으면 등록한 API 키를 지우고 PIN도 없애요. 키는 다시 등록해야 하고, AI 엔진은 ML Kit으로 돌아가요.';

  @override
  String get pinResetConfirm => '키 삭제하고 초기화';

  @override
  String get pinCancel => '취소';

  @override
  String get aiAgeTitle => '만 18세 이상이에요';

  @override
  String get aiAgeDetail =>
      'Gemini · Groq 약관상 만 18세 미만은 AI 번역을 쓸 수 없어요. 확인해야 AI 번역을 켤 수 있어요.';

  @override
  String get aiNoticeTitle => '데이터 전송 안내';

  @override
  String get aiNoticeBody =>
      'AI 번역을 켜면 화면에서 읽은 글자가 내가 고른 AI 제공자(Google Gemini 또는 Groq)로 전송돼요. Gemini 무료 등급에서는 구글이 이 글을 서비스 개선과 검토에 쓸 수 있어요. 비밀번호나 개인정보가 보이는 화면은 번역하지 마세요.';

  @override
  String get aiOptionsTitle => '번역 옵션';

  @override
  String get aiToneTitle => '말투';

  @override
  String get aiToneHint => 'AI 번역에만 적용돼요. 대상 언어에 높임말 구분이 있을 때 효과가 커요.';

  @override
  String get aiToneStandard => '기본';

  @override
  String get aiToneFormal => '존댓말';

  @override
  String get aiToneInformal => '반말';

  @override
  String get aiGlossaryTitle => '용어집';

  @override
  String get aiGlossaryDetail =>
      '원문 표현을 항상 정한 번역어로 옮겨요. 번역할 글에 나온 항목만 AI로 보내요.';

  @override
  String get aiGlossarySourceHint => '원문 (예: Mana)';

  @override
  String get aiGlossaryTargetHint => '번역어 (예: 마나)';

  @override
  String get aiGlossaryAdd => '용어 추가';

  @override
  String get aiGlossaryRemove => '삭제';

  @override
  String get aiGlossaryEmpty => '아직 등록한 용어가 없어요';

  @override
  String aiGlossaryFull(int max) {
    return '용어는 최대 $max개까지 등록할 수 있어요';
  }

  @override
  String get settingsSectionCapture => '캡처';

  @override
  String get settingsDefaultCaptureMode => '기본 캡처 모드';

  @override
  String get settingsResetFixedRegion => '고정 영역 초기화';

  @override
  String get settingsResetFixedRegionEmpty => '저장된 고정 영역이 없어요';

  @override
  String get settingsSectionDisplay => '표시';

  @override
  String get settingsDisplayMode => '결과 표시 방식';

  @override
  String get displayModeList => '목록';

  @override
  String get displayModeParagraph => '문단';

  @override
  String get displayModeOverlay => '원문 위에 덮기';

  @override
  String get settingsButtonSize => '플로팅 버튼 크기';

  @override
  String get settingsButtonOpacity => '플로팅 버튼 투명도';

  @override
  String get settingsQuickLanguages => '빠른 언어';

  @override
  String get settingsQuickLanguagesDetail => '플로팅 버튼 길게 누르기 메뉴에 보일 언어';

  @override
  String get quickLanguagesTitle => '빠른 언어 편집';

  @override
  String quickLanguagesHint(int count, int max, int min) {
    return '$count/$max개 선택 · 최소 $min개. 누르면 켜고 꺼요.';
  }

  @override
  String get settingsSectionAuto => '자동 번역';

  @override
  String get settingsAutoTranslate => '화면이 바뀌면 자동으로 번역';

  @override
  String get settingsAutoTranslateDetail =>
      '번역한 뒤 화면을 가볍게 지켜보다가, 글자가 바뀌거나 스크롤이 멈추면 바로 번역을 준비해요. 안 바뀐 글자는 건너뛰어요. 켜 두면 배터리를 더 쓰고 기기가 따뜻해질 수 있어요.';

  @override
  String get settingsAutoTranslateUnavailable =>
      '캡처 영역이 전체 화면이나 고정 영역일 때만 쓸 수 있어요.';

  @override
  String get settingsAutoTranslateOverlayOnly =>
      '원문 위에 덮기(오버레이) 표시에서만 사용할 수 있어요.';

  @override
  String get settingsAutoTranslateTurnedOff => '결과 표시를 바꿔서 자동 번역을 껐어요';

  @override
  String get settingsHideOverlayOnly => '원문 위에 덮기에서만';

  @override
  String get settingsAutoShowDelay => '새 번역을 보여 줄 시점';

  @override
  String get settingsHideAfterInteraction => '화면을 조작하면 결과 닫기';

  @override
  String get settingsAutoInstant => '바로';

  @override
  String get settingsAutoNever => '직접 닫기';

  @override
  String secondsShort(String value) {
    return '$value초';
  }

  @override
  String get settingsSectionEtc => '기타';

  @override
  String get settingsAbout => '앱 정보';

  @override
  String get modelsTitle => '언어 모델';

  @override
  String get modelsHeadline => '기기 내 번역 언어';

  @override
  String get modelsHighlight => '기기 내';

  @override
  String get modelsBody => '언어마다 약 30MB예요. 받아 두면 인터넷 없이도 번역해요.';

  @override
  String get modelsWifiOnly => 'Wi-Fi에서만 받기';

  @override
  String get modelsWifiOnlyDetail => '모바일 데이터를 쓰지 않아요';

  @override
  String get modelsInstalled => '설치됨';

  @override
  String get modelsNotInstalled => '받지 않음';

  @override
  String get modelsDownloading => '받는 중';

  @override
  String get modelsDownloadFailed => '받지 못했어요. 인터넷 연결을 확인해 주세요';

  @override
  String modelsSize(int size) {
    return '약 ${size}MB';
  }

  @override
  String get modelsDownload => '받기';

  @override
  String get modelsDelete => '삭제';

  @override
  String get modelsCancel => '취소';

  @override
  String get modelsSectionInstalled => '받은 언어';

  @override
  String get modelsSectionAvailable => '받을 수 있는 언어';

  @override
  String get modelsTargetOnly => '대상 언어 전용';

  @override
  String get aboutTitle => '앱 정보';

  @override
  String get aboutVersion => '버전';

  @override
  String get aboutPrivacy => '개인정보 처리방침';

  @override
  String get aboutLicenses => '오픈소스 라이선스';

  @override
  String get aboutPending => '준비 중';

  @override
  String get vocabTitle => '단어장';

  @override
  String get vocabHomeHint => '저장한 단어를 모아 봐요';

  @override
  String get vocabEmpty => '아직 단어장이 없어요';

  @override
  String get vocabEmptyHint => '만들어 두면 번역 중 단어를 바로 저장할 수 있어요';

  @override
  String get vocabNewBook => '새 단어장';

  @override
  String get vocabNameHint => '단어장 이름';

  @override
  String get vocabCreate => '만들기';

  @override
  String get vocabRename => '이름 변경';

  @override
  String get vocabDelete => '삭제';

  @override
  String get vocabCancel => '취소';

  @override
  String get vocabSave => '저장';

  @override
  String get vocabNameTaken => '같은 이름의 단어장이 있어요';

  @override
  String vocabWordCount(int count) {
    return '단어 $count개';
  }

  @override
  String vocabMemorizedCount(int count) {
    return '외움 $count개';
  }

  @override
  String vocabDeleteBookTitle(String name) {
    return '$name 삭제할까요?';
  }

  @override
  String get vocabDeleteBookBody =>
      '단어장에서만 사라져요. 다른 단어장에도 있는 단어는 그대로 남고, 어디에도 없는 단어는 함께 삭제돼요.';

  @override
  String get vocabSearchHint => '단어 검색';

  @override
  String get vocabSortNewest => '최신순';

  @override
  String get vocabSortOldest => '오래된순';

  @override
  String get vocabSortAlphabetical => '이름순';

  @override
  String get vocabSortAccuracyHigh => '정답률 높은순';

  @override
  String get vocabSortAccuracyLow => '정답률 낮은순';

  @override
  String get vocabSortLabel => '정렬';

  @override
  String get vocabFilterLabel => '필터';

  @override
  String get vocabFilterAll => '전체';

  @override
  String get vocabFilterNotStudied => '아직 안 푼 단어';

  @override
  String get vocabFilterLow => '정답률 50% 미만';

  @override
  String get vocabFilterMid => '정답률 50~80%';

  @override
  String get vocabFilterHigh => '정답률 80% 이상';

  @override
  String vocabAccuracy(int percent) {
    return '정답률 $percent%';
  }

  @override
  String vocabAccuracyDetail(int correct, int attempt) {
    return '$correct/$attempt';
  }

  @override
  String vocabBookAccuracy(int percent, int correct, int attempt) {
    return '전체 정답률 $percent% ($correct/$attempt)';
  }

  @override
  String get vocabNoWords => '이 단어장은 비어 있어요';

  @override
  String get vocabSearchBooks => '단어장';

  @override
  String get vocabSearchWords => '단어';

  @override
  String get vocabNoResult => '찾는 단어가 없어요';

  @override
  String get vocabMove => '다른 단어장으로 이동';

  @override
  String get vocabMoveTitle => '이동할 단어장';

  @override
  String get vocabMoveNoOther => '이동할 다른 단어장이 없어요';

  @override
  String get vocabMemorizedLabel => '외운 단어';

  @override
  String get vocabWordDetailTitle => '단어 상세';

  @override
  String get vocabMeaning => '뜻';

  @override
  String get vocabPronunciation => '발음';

  @override
  String get vocabPartOfSpeech => '품사';

  @override
  String get vocabContextMeaning => '문맥 뜻';

  @override
  String get vocabSentence => '문맥 예문';

  @override
  String get vocabSourceApp => '출처';

  @override
  String get vocabSavedAt => '저장한 날';

  @override
  String get vocabAddTo => '다른 단어장에도 넣기';

  @override
  String get vocabAddToTitle => '넣을 단어장';

  @override
  String get vocabAddedToast => '단어장에 넣었어요';

  @override
  String get vocabAddDuplicate => '그 단어장에 같은 단어가 이미 있어요';

  @override
  String get vocabRemoveFromBook => '단어장에서 빼기';

  @override
  String get vocabRemoveFromBookTitle => '이 단어장에서 뺄까요?';

  @override
  String get vocabAddMeaning => '뜻 추가';

  @override
  String get vocabAddMeaningTitle => '뜻 추가';

  @override
  String get vocabEditMeaningTitle => '뜻 수정';

  @override
  String get vocabSameWordTitle => '이미 저장된 단어예요';

  @override
  String get vocabSameWordAdd => '뜻 추가';

  @override
  String get vocabAlreadyInBook => '이 단어장에 이미 있는 단어예요';

  @override
  String get vocabMeaningDuplicate => '같은 뜻이 이미 있어요';

  @override
  String get vocabMeaningLast => '마지막 뜻은 지울 수 없어요';

  @override
  String get vocabMeaningDeleteTitle => '이 뜻을 삭제할까요?';

  @override
  String get vocabProgressByBook => '단어장별 진도';

  @override
  String get vocabMemorizedShort => '외움';

  @override
  String get vocabNotMemorizedShort => '외우는 중';

  @override
  String vocabMeaningN(int n) {
    return '뜻 $n';
  }

  @override
  String vocabSameWordMessage(String word, String meanings) {
    return '“$word”에 뜻을 추가할까요?\n기존 뜻: $meanings';
  }

  @override
  String get vocabAllWords => '전체 단어';

  @override
  String vocabAllWordsCount(int count) {
    return '$count개';
  }

  @override
  String vocabMoreMeanings(int count) {
    return '외 $count개';
  }

  @override
  String vocabOverallAccuracy(int percent, int correct, int attempt) {
    return '전체 정답률 $percent% ($correct/$attempt)';
  }

  @override
  String get vocabDeleteWord => '단어 삭제';

  @override
  String get vocabDeleteWordTitle => '이 단어를 삭제할까요?';

  @override
  String get vocabWordGone => '이미 지워진 단어예요';

  @override
  String get vocabAddWord => '단어 추가';

  @override
  String get vocabAddToBook => '단어장에 추가';

  @override
  String get vocabWordHint => '단어';

  @override
  String get vocabMeaningHint => '뜻';

  @override
  String get vocabPronunciationHint => '발음 (선택)';

  @override
  String get vocabPartOfSpeechHint => '품사 (선택)';

  @override
  String get vocabContextMeaningHint => '문맥 뜻 (선택)';

  @override
  String get vocabSentenceHint => '예문 (선택)';

  @override
  String get vocabOptPronunciation => '발음';

  @override
  String get vocabOptPartOfSpeech => '품사';

  @override
  String get vocabOptContextMeaning => '문맥 뜻';

  @override
  String get vocabOptSentence => '예문';

  @override
  String get vocabOptRemove => '빼기';

  @override
  String get vocabSaveTo => '저장할 단어장';

  @override
  String vocabSavedTo(String name) {
    return '‘$name’에 저장했어요';
  }

  @override
  String get vocabEditWord => '단어 수정';

  @override
  String get vocabEdited => '단어를 수정했어요';

  @override
  String get vocabEditFailed => '수정하지 못했어요. 같은 단어가 이미 있는지 확인해 주세요';

  @override
  String get vocabSaveFailed => '저장하지 못했어요. 단어와 뜻을 확인해 주세요';

  @override
  String get vocabHistoryAddTitle => '기록에서 단어 추가';

  @override
  String get learnTitle => '학습';

  @override
  String get learnPickBook => '학습할 단어장';

  @override
  String get learnNoBooks => '단어장이 아직 없어요';

  @override
  String get learnNoBooksHint => '번역 결과나 기록에서 단어를 저장하면 여기서 학습할 수 있어요';

  @override
  String get learnPickBookHint => '함께 학습할 단어장을 하나 이상 고르세요.';

  @override
  String learnPickBookDone(int count) {
    return '$count개 선택 완료';
  }

  @override
  String get learnBook => '단어장';

  @override
  String learnBookStats(int count, int memorized) {
    return '단어 $count개 · 외움 $memorized개';
  }

  @override
  String get learnTypes => '학습 유형';

  @override
  String get learnTest => '테스트';

  @override
  String get learnTestHint => '객관식 · 입력';

  @override
  String get learnTestNeedWords => '단어를 하나 이상 저장하면 볼 수 있어요';

  @override
  String get learnCards => '카드';

  @override
  String get learnGames => '미니게임';

  @override
  String get learnMatch => '짝 맞추기';

  @override
  String get learnCardsHint => '뒤집어서 외우기';

  @override
  String get cardsTitle => '카드 학습';

  @override
  String cardsProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String cardsUnknownCount(int count) {
    return '못 외움 $count';
  }

  @override
  String cardsKnownCount(int count) {
    return '외움 $count';
  }

  @override
  String get cardsFlipHint => '탭하면 뒤집혀요';

  @override
  String get cardsSwipeHint => '왼쪽으로 밀면 못 외움, 오른쪽으로 밀면 외움';

  @override
  String get cardsKnown => '외웠어요';

  @override
  String get cardsUnknown => '아직 몰라요';

  @override
  String get cardsResultTitle => '카드 학습 결과';

  @override
  String cardsResultSummary(int known, int unknown) {
    return '$known개 외우고 $unknown개는 더 봐야 해요';
  }

  @override
  String get cardsAllKnown => '모두 외웠어요!';

  @override
  String get cardsReviewUnknown => '못 외운 단어만 다시 보기';

  @override
  String get cardsRestart => '처음부터 다시';

  @override
  String get cardsDone => '끝내기';

  @override
  String get cardsUnknownWords => '못 외운 단어';

  @override
  String get learnMatchHint => '선 잇기';

  @override
  String get learnFall => '떨어지는 단어';

  @override
  String get learnAssemble => '단어 조립';

  @override
  String get matchTitle => '짝 맞추기';

  @override
  String matchScore(int score) {
    return '점수 $score';
  }

  @override
  String matchRemaining(int count) {
    return '남은 단어 $count개';
  }

  @override
  String get matchHint => '단어를 끌어서 맞는 뜻에 이어 보세요';

  @override
  String get matchResultTitle => '선 잇기 결과';

  @override
  String get matchRetry => '다시 하기';

  @override
  String get learnFallHint => '타이핑 게임';

  @override
  String get fallTitle => '떨어지는 단어';

  @override
  String get fallRules => '블록이 바닥에 닿으면 목숨이 줄어요. 목숨 3개, 점점 빨라져요';

  @override
  String get fallModeMeaning => '단어 → 뜻';

  @override
  String get fallModeSpelling => '뜻 → 철자';

  @override
  String get fallModeMeaningHint => '떨어지는 단어를 보고 뜻을 입력해요. 쉼표로 나뉜 뜻은 하나만 써도 돼요';

  @override
  String get fallModeSpellingHint => '떨어지는 뜻을 보고 단어를 입력해요. 대소문자는 무시해요';

  @override
  String get fallInputMeaning => '뜻을 입력하세요';

  @override
  String get fallInputSpelling => '단어를 입력하세요';

  @override
  String get fallResultTitle => '하강형 타이핑 결과';

  @override
  String fallDestroyed(int count) {
    return '$count개 없앴어요';
  }

  @override
  String get fallSend => '보내기';

  @override
  String get fallSpeed => '낙하 속도';

  @override
  String fallSpeedValue(String value) {
    return '$value배';
  }

  @override
  String get fallSlow => '느리게';

  @override
  String get fallFast => '빠르게';

  @override
  String fallCombo(int count) {
    return '$count콤보';
  }

  @override
  String get fallMissedWords => '놓친 단어';

  @override
  String get learnAssembleHint => '조각 맞추기';

  @override
  String get assembleTitle => '단어 조립';

  @override
  String get assembleModePieces => '조각 고르기';

  @override
  String get assembleModeLetters => '글자 순서 맞추기';

  @override
  String get assembleModePiecesHint =>
      '빈 칸에서 시작해요. 조각 카드를 골라 단어를 만들어요. 다른 단어의 조각(함정)도 섞여 있어요';

  @override
  String get assembleModeLettersHint =>
      '섞인 글자가 한 줄로 놓여 있어요. 글자를 끌어 자리를 바꿔 단어를 맞춰요. 카드를 고르지 않아요';

  @override
  String get assembleSlot => '완성할 단어';

  @override
  String get assembleSlotHint => '카드를 여기로 끌어 넣어요';

  @override
  String get assembleCards => '카드';

  @override
  String get assembleSortTitle => '글자 순서 맞추기';

  @override
  String get assembleSortHint => '글자를 끌어서 자리를 바꿔요. 두 글자를 차례로 눌러도 바뀌어요';

  @override
  String get assembleUndo => '되돌리기';

  @override
  String get assembleDragHint => '끌어서 넣거나 눌러서 채워요. 놓은 카드를 끌면 순서를 바꿔요';

  @override
  String get assembleResultTitle => '단어 조립 결과';

  @override
  String get wotdSpeak => '발음 듣기';

  @override
  String get wotdTitle => '오늘의 단어';

  @override
  String get wotdAnother => '다른 단어';

  @override
  String get wotdReveal => '뜻 보기';

  @override
  String get learnComingSoon => '준비 중이에요';

  @override
  String get testTitle => '암기 테스트';

  @override
  String get testStart => '시작하기';

  @override
  String testQuestionCount(int count) {
    return '$count문제';
  }

  @override
  String get testMode => '방식';

  @override
  String get testModeChoice => '4지선다';

  @override
  String get testModeTyping => '직접 입력';

  @override
  String get testModeChoiceHint => '단어를 보고 보기 4개 중 맞는 뜻을 골라요';

  @override
  String get testModeTypingHint => '뜻을 보고 단어를 직접 써요. 대소문자와 앞뒤 공백은 무시해요';

  @override
  String testChoiceUnavailable(int min) {
    return '4지선다는 단어장 전체에 단어가 $min개 이상일 때 쓸 수 있어요';
  }

  @override
  String get testCannotStart => '문제를 만들지 못했어요. 단어를 더 저장해 주세요';

  @override
  String testProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String testCorrectSoFar(int count) {
    return '정답 $count개';
  }

  @override
  String get testPromptMeaning => '뜻에 맞는 단어를 입력하세요';

  @override
  String get testPromptWord => '단어의 뜻은?';

  @override
  String get testAnswerHint => '단어를 입력하세요';

  @override
  String get testSubmit => '확인';

  @override
  String get testNext => '다음';

  @override
  String get testSeeResult => '결과 보기';

  @override
  String get testCorrect => '정답이에요!';

  @override
  String get testWrongTitle => '오답이에요';

  @override
  String get testAnswerLabel => '정답';

  @override
  String testWrong(String answer) {
    return '정답: $answer';
  }

  @override
  String get testResultTitle => '테스트 결과';

  @override
  String testScore(int correct, int total) {
    return '$correct / $total';
  }

  @override
  String get testPerfect => '모두 맞혔어요!';

  @override
  String testWrongCount(int count) {
    return '틀린 단어 $count개';
  }

  @override
  String get testWrongWords => '틀린 단어';

  @override
  String testYourAnswer(String answer) {
    return '내 답: $answer';
  }

  @override
  String get testRetry => '다시 풀기';

  @override
  String get testRetryWrong => '틀린 단어 다시 풀기';

  @override
  String get testDone => '확인';

  @override
  String get vocabStudy => '단어 학습';

  @override
  String get vocabStudyHint => '암기 테스트로 단어를 확인해요';

  @override
  String get engineGemma => 'Gemma (기기 안 AI)';

  @override
  String get engineGemmaDetail => '인터넷 · 키 없이 기기에서 AI 번역 · 모델 받기 필요';

  @override
  String get engineNeedsModel => 'Gemma 모델을 먼저 받아야 해요';

  @override
  String get settingsGemma => 'Gemma 모델 관리';

  @override
  String get settingsGemmaDetail => '기기 안 AI 번역 모델 받기 · 삭제';

  @override
  String get gemmaTitle => '전용 번역 AI';

  @override
  String get gemmaIntro =>
      '번역할 글을 인터넷으로 보내지 않고, 기기 안에서 Gemma AI 모델이 직접 번역해요. API 키도 필요 없어요. 처음 한 번 모델을 받아야 하고, 기기가 느리거나 뜨거워질 수 있어요.';

  @override
  String get gemmaModelName => 'Gemma 3 1B (int4)';

  @override
  String get gemmaStateReady => '받음 · 쓸 수 있어요';

  @override
  String gemmaStateDownloading(int percent, int size) {
    return '받는 중 $percent% · 약 ${size}MB';
  }

  @override
  String gemmaStateNotDownloaded(int size) {
    return '아직 받지 않았어요 · 약 ${size}MB';
  }

  @override
  String get gemmaCancel => '받기 취소';

  @override
  String get gemmaResume => '이어서 받기';

  @override
  String get gemmaDeleteTitle => 'Gemma 모델을 지울까요?';

  @override
  String get gemmaDeleteBody => '기기에서 모델 파일이 지워져요. 다시 쓰려면 새로 받아야 해요.';

  @override
  String get gemmaUse => 'Gemma로 번역하기';

  @override
  String get gemmaUseDetail =>
      '켜면 Gemma를 1순위로 써요. 실패하면 다른 AI → ML Kit 순으로 넘어가요';

  @override
  String gemmaRamLow(String device, String min) {
    return '이 기기의 메모리(${device}GB)가 모델을 돌리기에 부족해요. 최소 ${min}GB가 필요해요.';
  }

  @override
  String get gemmaTokenTitle => 'Hugging Face 토큰';

  @override
  String get gemmaTokenIntro =>
      'Gemma 모델은 사용 조건에 동의한 사람만 받을 수 있어요. ① Hugging Face에 로그인해 모델 페이지에서 Gemma 사용 조건에 동의하고 ② 읽기(Read) 토큰을 만들어 아래에 붙여 넣으세요. 토큰은 암호화되어 이 기기에만 저장돼요.';

  @override
  String get gemmaTokenHint => 'Hugging Face 토큰 (hf_...)';

  @override
  String get gemmaTokenSavedHint => '저장된 토큰이 있어요 · 새로 붙여 넣으면 바뀌어요';

  @override
  String get gemmaTokenSaved => '토큰을 저장했어요';

  @override
  String get gemmaTokenRemove => '저장된 토큰 지우기';

  @override
  String get gemmaLicenseLink => '모델 페이지에서 사용 조건 동의하기';

  @override
  String get gemmaTokenLink => 'Hugging Face에서 토큰 만들기';

  @override
  String get gemmaErrorToken =>
      '모델을 받으려면 Hugging Face 토큰이 필요해요. 토큰을 붙여 넣고 저장한 뒤 다시 받아 주세요.';

  @override
  String get gemmaErrorLicense =>
      '토큰은 확인됐지만 Gemma 사용 조건에 아직 동의하지 않았어요. 모델 페이지에서 동의한 뒤 다시 받아 주세요.';

  @override
  String get gemmaErrorNetwork =>
      '받지 못했어요. 인터넷 연결을 확인하거나, Wi-Fi 전용 설정이면 Wi-Fi에 연결해 주세요.';

  @override
  String get gemmaErrorSpace => '저장 공간이 부족해요. 공간을 확보한 뒤 다시 받아 주세요.';

  @override
  String get gemmaErrorUnknown => '모델을 받지 못했어요. 잠시 뒤 다시 시도해 주세요.';

  @override
  String get gemmaFootnote =>
      '모델 파일은 기기 안에만 저장되고, 번역은 인터넷 없이 기기에서 처리돼요. 모델에는 Gemma 이용 약관이 적용돼요.';

  @override
  String get navVocabulary => '단어장';

  @override
  String get navHistory => '기록';

  @override
  String get homeSectionStudy => '학습';

  @override
  String homeStudySummary(int books, int words) {
    return '단어장 $books개 · $words개';
  }

  @override
  String get homeStudyEmpty => '번역에서 단어를 저장하면 여기서 학습할 수 있어요';

  @override
  String get homeStudyStart => '학습 시작';

  @override
  String get settingsSectionTheme => '테마';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get themeSystem => '시스템';

  @override
  String get homeStudyRecord => '학습 기록';

  @override
  String get homeStatMemorized => '외운 단어';

  @override
  String get homeStreakUnit => '일 연속';

  @override
  String get homeStreakStart => '오늘 공부하면 연속 기록이 시작돼요';

  @override
  String get homeStreakKeep => '오늘 학습하면 연속이 이어져요';

  @override
  String get homeStreakDone => '오늘 학습 완료!';

  @override
  String homeStreakBest(int days) {
    return '최고 $days일';
  }

  @override
  String homeMemorizedOf(int words) {
    return '전체 $words개 중';
  }

  @override
  String get homeRankTitle => '내 단어장 순위';

  @override
  String homeRankCount(int count) {
    return '$count개';
  }

  @override
  String get navTranslate => '번역';

  @override
  String get navTranslateRun => '번역 실행';

  @override
  String get navTranslateSettings => '번역 설정';

  @override
  String get navTranslateStop => '번역 끄기';

  @override
  String get homeLearnModes => '카드 · 테스트 · 게임';

  @override
  String get homeCaptureMode => '캡처 모드';

  @override
  String get homeLanguagesTile => '언어 · 모델';

  @override
  String get homeToday => '오늘';

  @override
  String homeMemorizedRatio(int memorized, int words) {
    return '외운 단어 $memorized / $words';
  }

  @override
  String homeTopBook(String name) {
    return '내 단어장 1위 · $name';
  }

  @override
  String get vocabMyBooks => '내 단어장';

  @override
  String get vocabMenu => '단어장 메뉴';

  @override
  String get vocabTakeTest => '테스트 보기';

  @override
  String vocabWordsBand(int count) {
    return '단어 $count';
  }

  @override
  String learnStartWith(String mode) {
    return '$mode 시작';
  }

  @override
  String get recordStudy => '학습 기록';

  @override
  String recordTodayRatio(int percent) {
    return '오늘 목표 $percent% 달성';
  }

  @override
  String get recordLegend => '목표 달성률만큼 채워져요';

  @override
  String get recordTranslations => '번역 기록';

  @override
  String get recordPrevMonth => '이전 달';

  @override
  String get recordNextMonth => '다음 달';

  @override
  String get recordPickMonth => '연 · 월 고르기';

  @override
  String get recordPrevYear => '이전 해';

  @override
  String get recordNextYear => '다음 해';

  @override
  String goalDayTitle(String date) {
    return '$date 목표';
  }

  @override
  String goalDoneCount(int done, int total) {
    return '$done/$total 달성';
  }

  @override
  String get goalSettings => '목표 설정';

  @override
  String get goalSettingsTitle => '학습 목표';

  @override
  String get goalMemorized => '외운 단어';

  @override
  String get goalMinutes => '학습 시간';

  @override
  String get goalSessions => '학습 횟수';

  @override
  String get goalMemorizedHint => '단어를 외움으로 표시하면 세어져요';

  @override
  String get goalMinutesHint => '앱을 사용한 시간이에요';

  @override
  String get goalSessionsHint => '카드 · 테스트 · 게임을 끝낸 횟수예요';

  @override
  String goalValueWords(int value, int target) {
    return '$value / $target단어';
  }

  @override
  String goalValueMinutes(int value, int target) {
    return '$value / $target분';
  }

  @override
  String goalValueSessions(int value, int target) {
    return '$value / $target회';
  }

  @override
  String goalTargetWords(int n) {
    return '$n개';
  }

  @override
  String goalTargetMinutes(int n) {
    return '$n분';
  }

  @override
  String goalTargetSessions(int n) {
    return '$n회';
  }

  @override
  String goalRatio(int percent) {
    return '달성률 $percent%';
  }

  @override
  String get goalDone => '달성 완료';

  @override
  String get goalDaily => '매일';

  @override
  String get goalOnlyThisDay => '이 날만';

  @override
  String get goalAddForDay => '이 날 목표 추가';

  @override
  String get goalAddDaily => '매일 목표 추가';

  @override
  String get goalAutoSection => '매일 목표 · 자동 집계';

  @override
  String get goalCustomSection => '매일 목표 · 직접 체크';

  @override
  String get goalSettingsNote =>
      '매일 목표는 바꾼 값이 오늘부터 적용되고 지난 기록은 그대로예요. 점이 있는 날은 그 날만의 목표가 있어요.';

  @override
  String get goalNone => '아직 목표가 없어요. 목표 설정에서 정해 보세요.';

  @override
  String get goalTitleHint => '예) 단어 15개 외우기';

  @override
  String get goalTargetHintWords => '하루에 몇 개를 외우면 달성인지 정해요.';

  @override
  String get goalTargetHintTime => '하루에 앱을 몇 분 사용하면 달성인지 정해요.';

  @override
  String get goalTargetHintCount => '카드 · 테스트 · 게임을 하루에 몇 번 끝내면 달성인지 정해요.';

  @override
  String get goalHourUnit => '시간';

  @override
  String get goalMinuteUnit => '분';

  @override
  String get goalTimeWheelHint => '시간과 분을 각각 돌려서 골라요 · 분은 5분 단위';

  @override
  String get goalTargetHint => '하루에 얼마나 하면 달성인지 정해요.';

  @override
  String get goalRemove => '목표 빼기';

  @override
  String homeGoalToday(int done, int total) {
    return '오늘 $done / $total 달성';
  }

  @override
  String get homeGoalNone => '목표를 정해 보세요';

  @override
  String get homeWrongWords => '모르는 단어';

  @override
  String get homeReview => '복습하기';

  @override
  String homeWrongCount(int n) {
    return '$n번 틀림';
  }

  @override
  String get vocabColor => '색 바꾸기';

  @override
  String get wordbookEditTitle => '단어장 수정';

  @override
  String get wordbookFieldName => '이름';

  @override
  String get wordbookFieldColor => '색';

  @override
  String get wordbookFieldIcon => '아이콘';

  @override
  String get wordbookSectionTag => '태그';

  @override
  String get wordbookTagLanguage => '언어';

  @override
  String get wordbookTagLanguageHint => '단어장 목록에서 언어별로 걸러 볼 때 써요';

  @override
  String get wordbookTagNone => '정하지 않음';

  @override
  String get vocabMenuEdit => '단어장 수정';

  @override
  String get vocabMenuSort => '단어 정렬';

  @override
  String get vocabMenuView => '보기 방식';

  @override
  String get vocabMenuDeleteBook => '단어장 삭제';

  @override
  String get vocabViewBoth => '단어와 뜻 모두';

  @override
  String get vocabViewWordOnly => '단어만';

  @override
  String get vocabViewMeaningOnly => '뜻만';

  @override
  String get vocabViewHint => '모든 단어 목록에 똑같이 적용돼요. 가려진 쪽은 눌러서 뒤집어 볼 수 있어요.';

  @override
  String get vocabSortSheetTitle => '단어 정렬';

  @override
  String get vocabActionDetail => '단어 상세 보기';

  @override
  String get vocabActionMemorize => '외움으로 표시';

  @override
  String get vocabActionUnmemorize => '외움 해제';

  @override
  String get settingsSectionTranslate => '번역';

  @override
  String get translateSettingsTitle => '번역 설정';

  @override
  String get translateSettingsHint => '번역 엔진 · 캡처 · 표시 · 자동 번역';

  @override
  String get learnRange => '학습 범위';

  @override
  String get learnRangeAll => '전체';

  @override
  String get learnRangePart => '일부만';

  @override
  String learnRangeOf(int total, int n) {
    return '$total단어 중 $n개';
  }

  @override
  String learnRangeCount(int n) {
    return '$n개';
  }

  @override
  String get learnWrongBook => '오답 단어장';

  @override
  String get learnWrongBookHint => '틀린 적 있는 단어만 · 외우면 빠져요';

  @override
  String get learnMakeWord => '단어 만들기';

  @override
  String get learnMakeWordHint => '새 단어 추가';

  @override
  String get settingsSheetConfirm => '확인';

  @override
  String get captureHintFull => '화면 전체를 한 번에 번역해요';

  @override
  String get captureHintRegion => '번역할 영역을 끌어서 골라요';

  @override
  String get captureHintFixed => '저장해 둔 영역만 번역해요';

  @override
  String get displayHintList => '블록마다 원문과 번역을 나눠 보여요';

  @override
  String get displayHintParagraph => '한 문단으로 이어서 보여요';

  @override
  String get displayHintOverlay => '화면 글자 위치에 번역을 덮어요';

  @override
  String get onboardingIntro4Title => '카드와 게임으로\n꾸준히 외워요';

  @override
  String get onboardingIntro4Highlight => '꾸준히';

  @override
  String get onboardingIntro4Body => '카드, 테스트, 게임으로 외우고 목표를 달성해 매일 기록을 이어가요.';

  @override
  String get onboardingGoalTitle => '하루 학습 목표를\n정해요';

  @override
  String get onboardingGoalHighlight => '학습 목표';

  @override
  String get onboardingGoalBody =>
      '자동으로 세어 주는 목표를 켜 보세요. 직접 체크할 목표는 나중에 추가할 수 있어요.';

  @override
  String get onboardingGoalAuto => '자동 집계 · 추천';

  @override
  String get onboardingGoalManual => '직접 체크 · 추천';

  @override
  String get onboardingGoalSample => '예문 5개 읽기';

  @override
  String get onboardingGoalLater => '나중에 하기';

  @override
  String get adLabel => '광고';

  @override
  String adBanner(String size) {
    return '배너 광고 · $size';
  }

  @override
  String homeWeekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get homeWeekPick => '주 고르기';

  @override
  String get homeWeekPrev => '이전 주';

  @override
  String get homeWeekNext => '다음 주';

  @override
  String get homeWrongEmpty => '아직 틀린 단어가 없어요';

  @override
  String adLargeBanner(String size) {
    return '대형 배너 · $size';
  }

  @override
  String vocabWordsShort(int count) {
    return '$count단어';
  }

  @override
  String get vocabBuiltIn => '기본 제공';

  @override
  String get vocabBuiltInEmpty => '아직 기본 제공 단어장이 없어요';

  @override
  String get vocabBuiltInEmptyHint => '준비되면 여기에서 바로 외울 수 있어요';

  @override
  String get vocabSeeAll => '전체 보기';

  @override
  String vocabBuiltInMemorized(int memorized, int words) {
    return '외움 $memorized / $words';
  }

  @override
  String get vocabNoSample => '아직 단어가 없어요';

  @override
  String get vocabGroupByBook => '단어장별';

  @override
  String get vocabMineRecent => '최근 학습순';

  @override
  String get vocabMineName => '이름순';

  @override
  String get vocabMineCount => '단어 많은 순';

  @override
  String get searchHint => '단어 · 단어장 검색';

  @override
  String searchLanguages(int count) {
    return '언어 · 인기순 $count개';
  }

  @override
  String get searchAll => '전체';

  @override
  String get searchRecent => '최근 검색';

  @override
  String get searchClearAll => '전체 삭제';

  @override
  String get searchRecentEmpty => '최근 검색어가 없어요';

  @override
  String searchBooksBand(int count) {
    return '단어장 $count';
  }

  @override
  String searchWordsBand(int count) {
    return '단어 $count';
  }

  @override
  String get searchRemove => '지우기';

  @override
  String get vocabModeWordOnly => '단어만 보기';

  @override
  String get vocabModeMeaningOnly => '뜻만 보기';

  @override
  String get sourceAuto => '자동 감지';

  @override
  String get pairSource => '번역할 언어';

  @override
  String get pairTarget => '번역될 언어';

  @override
  String get pairSwap => '언어 바꾸기';

  @override
  String get seeDetail => '자세히 보기';

  @override
  String settingsGoalCount(int count) {
    return '목표 $count개';
  }

  @override
  String get settingsWordAlarm => '오늘의 단어 알림';

  @override
  String get settingsWordView => '단어 보기 방식';

  @override
  String get settingsSectionData => '데이터';

  @override
  String get settingsSaveHistory => '기록 저장';

  @override
  String get cacheTitle => '캐시 정리';

  @override
  String get cacheHeadline => '번역 캐시';

  @override
  String get cacheBody => '같은 문장을 다시 번역할 때 시간을 아껴 줘요.';

  @override
  String get cacheUsage => '사용량';

  @override
  String get cacheCurrent => '현재 용량';

  @override
  String get cacheLimit => '최대 용량';

  @override
  String get cacheAuto => '자동 정리';

  @override
  String get cacheAutoTrim => '한도를 넘으면 오래된 것부터 지우기';

  @override
  String get cacheClear => '캐시 비우기';

  @override
  String get cacheCleared => '캐시를 비웠어요';

  @override
  String get backupTitle => '백업 · 복원';

  @override
  String get backupSection => '백업';

  @override
  String get backupExport => '파일로 내보내기';

  @override
  String get backupExportHint => '단어장 · 학습 기록 · 설정';

  @override
  String get backupImport => '파일에서 가져오기';

  @override
  String get backupImportHint => '내보낸 파일로 복원해요';

  @override
  String get backupKeyNote => 'API 키는 백업에 포함되지 않아요.';

  @override
  String get notReady => '아직 준비 중이에요';

  @override
  String get aboutTagline => '화면 속 글자를 바로 번역해요.';

  @override
  String get aboutSectionLegal => '약관 · 라이선스';

  @override
  String get aboutTerms => '이용 약관';

  @override
  String get aboutGemmaTerms => 'Gemma 이용 약관';

  @override
  String quickLanguagesNote(int max) {
    return '플로팅 버튼 메뉴와 설정의 언어 메뉴에 먼저 보여요. 받은 언어에서 골라 추가해요. 최대 $max개까지 고를 수 있어요.';
  }

  @override
  String get quickRemove => '빼기';

  @override
  String get quickAdd => '언어 추가';

  @override
  String get quickAddTitle => '빠른 언어 추가';

  @override
  String get quickAddHint =>
      '받은 언어 중에서 골라요. 여러 개를 고를 수 있어요. 다른 언어를 쓰려면 먼저 \"받을 수 있는 언어\"에서 받아 주세요.';

  @override
  String get quickAddEmpty =>
      '추가할 수 있는 받은 언어가 없어요. 먼저 \"받을 수 있는 언어\"에서 받아 주세요.';

  @override
  String quickAddConfirm(int count) {
    return '$count개 추가';
  }

  @override
  String countItems(int count) {
    return '$count개';
  }

  @override
  String get modelsBase => '기본';

  @override
  String get modelsBaseLanguage => '기본 언어';

  @override
  String modelsSizeShort(int size) {
    return '${size}MB';
  }

  @override
  String modelsTotal(int size) {
    return '받은 언어 용량 ${size}MB';
  }

  @override
  String get modelsDownloadFailedShort => '받지 못했어요';

  @override
  String get enginePickTitle => '사용할 엔진';

  @override
  String get enginePickHint =>
      '위에서부터 차례로 번역을 시도하고, 실패하면 다음 엔진으로 넘어가요. 손잡이를 끌어 순서를 바꾸고, 쓰지 않을 AI는 끄세요.';

  @override
  String get enginePriority => '우선순위';

  @override
  String get engineAlways => '항상 사용';

  @override
  String get engineMlKitShort => '기본 · 무료 · 오프라인';

  @override
  String get engineInUse => '사용 중';

  @override
  String get engineReady => '준비됨';

  @override
  String get engineOff => '꺼짐';

  @override
  String get engineNotDownloaded => '받기 전';

  @override
  String get engineKeyNeeded => '키 필요';

  @override
  String get enginePrivateAi => '전용 번역 AI';

  @override
  String get enginePrivateAiHint => '기기 안에서 빠르게 번역';

  @override
  String get externalKeysTitle => '외부 AI 키';

  @override
  String get externalKeysHint => 'Gemini · Groq · 연령 확인';

  @override
  String get vocabViewBothShort => '단어 + 뜻';

  @override
  String get vocabViewBothHint => '한 줄에 둘 다 보여요';

  @override
  String get vocabViewWordOnlyHint => '뜻은 가려져요. 눌러서 확인해요';

  @override
  String get vocabViewMeaningOnlyHint => '단어는 가려져요. 눌러서 확인해요';

  @override
  String get vocabSortSheetHint =>
      '모든 단어 목록에 똑같이 적용돼요. 정답률은 테스트 · 게임에서 맞힌 비율이고, 아직 안 푼 단어는 맨 뒤로 가요.';

  @override
  String vocabMeaningsBand(int count) {
    return '뜻 $count';
  }

  @override
  String get vocabStudyingShort => '학습 중';

  @override
  String vocabProgressSolved(String status, int attempt, int correct) {
    return '$status · $attempt회 중 $correct회 정답';
  }

  @override
  String vocabProgressUnsolved(String status) {
    return '$status · 아직 안 풀었어요';
  }

  @override
  String vocabSourceFrom(String app) {
    return '번역 · $app';
  }

  @override
  String get vocabAddBook => '단어장 추가';

  @override
  String get vocabKeepOneBook => '단어장 하나에는 들어 있어야 해요';

  @override
  String get aiAgeBand => '연령 확인';

  @override
  String get aiAgeRow => '만 18세 이상이에요';

  @override
  String get aiAgeRowSub => 'Gemini · Groq 이용 약관 때문에 필요해요';

  @override
  String get apiKeyRow => 'API 키';

  @override
  String get apiKeyNone => '등록 안 됨';

  @override
  String get apiKeySet => '등록됨';

  @override
  String get apiKeyFootnote => '키는 이 기기에만 암호화해서 저장돼요. 서버로 보내지 않아요.';

  @override
  String get aiAgeNeeded => '연령 확인을 먼저 켜 주세요';

  @override
  String get aiAdvancedBand => '추가 설정';

  @override
  String get aiAdvancedRow => '고급 설정';

  @override
  String get aiAdvancedRowSub => '말투 · 용어집 · 키 PIN';

  @override
  String apiKeySheetTitle(String brand) {
    return '$brand API 키';
  }

  @override
  String get apiKeySheetHintGemini =>
      'Google AI Studio에서 발급한 키를 붙여 넣어 주세요. 번역할 글은 Google 서버로 보내져요.';

  @override
  String get apiKeySheetHintGroq =>
      'Groq Console에서 발급한 키를 붙여 넣어 주세요. 번역할 글은 Groq 서버로 보내져요.';

  @override
  String get apiKeyDelete => '키 삭제';

  @override
  String apiKeyDeleteTitle(String brand) {
    return '$brand API 키를 삭제할까요?';
  }

  @override
  String apiKeyDeleteBody(String brand) {
    return '이 기기에 저장된 키가 지워져요. $brand 번역을 쓰려면 키를 다시 넣어야 해요.';
  }

  @override
  String get apiKeySavedTested => '키를 저장했고 연결도 확인했어요';

  @override
  String apiKeySavedUntested(String reason) {
    return '키를 저장했지만 연결 확인에 실패했어요: $reason';
  }

  @override
  String get gemmaHeading => 'ScreEn 번역 AI';

  @override
  String get gemmaTagline => '게임 · UI 문장에 맞춘 기기 내 번역 모델이에요.';

  @override
  String get gemmaBadgeNone => '받기 전';

  @override
  String get gemmaBadgeLoading => '받는 중';

  @override
  String get gemmaBadgeReady => '받음';

  @override
  String get gemmaBadgeInUse => '사용 중';

  @override
  String get gemmaDeviceBand => '내 기기';

  @override
  String get gemmaRecommended => '추천 모델';

  @override
  String gemmaRamBasis(String gb) {
    return 'RAM ${gb}GB 기준';
  }

  @override
  String get gemmaTierStandard => '표준';

  @override
  String get gemmaTierUnsupported => '메모리 부족';

  @override
  String get gemmaSizeRow => '모델 크기';

  @override
  String gemmaAbout(String size) {
    return '약 $size';
  }

  @override
  String get gemmaFreeRow => '남은 저장공간';

  @override
  String get gemmaDownloadBand => '받기';

  @override
  String get gemmaWifiOnly => 'Wi-Fi에서만 받기';

  @override
  String gemmaDownloadButton(String size) {
    return '모델 받기 · 약 $size';
  }

  @override
  String get gemmaProgressRow => '모델 받는 중';

  @override
  String get gemmaModelBand => '모델';

  @override
  String get gemmaVersionRow => '버전';

  @override
  String get gemmaVersionValue => 'Gemma 3 1B · 표준';

  @override
  String get gemmaUsedRow => '사용 용량';

  @override
  String get gemmaUpdateRow => '업데이트 확인';

  @override
  String get gemmaUpToDate => '최신 버전';

  @override
  String get gemmaManageBand => '관리';

  @override
  String get gemmaDeleteRow => '모델 삭제';

  @override
  String get gemmaDeleteRowSub => '다시 받으면 또 사용할 수 있어요';

  @override
  String get learnStartTitle => '학습 시작';

  @override
  String get learnBooksHeader => '학습할 단어장';

  @override
  String learnBooksSummary(int books, int words) {
    return '· $books개 · $words단어';
  }

  @override
  String get learnChange => '변경';

  @override
  String get learnPickSheetTitle => '학습할 단어장 선택';

  @override
  String get learnSelectAll => '전체 선택';

  @override
  String get learnAuto => '자동';

  @override
  String get learnWordsUnit => '단어';

  @override
  String get resultTitle => '학습 결과';

  @override
  String get resultPerfect => '완벽해요!';

  @override
  String get resultGood => '잘했어요!';

  @override
  String get resultKeepGoing => '다시 도전해 봐요';

  @override
  String resultStreak(int days) {
    return '연속 $days일째';
  }

  @override
  String resultCorrect(int count) {
    return '맞힌 단어 $count';
  }

  @override
  String resultWrong(int count) {
    return '틀린 단어 $count';
  }

  @override
  String get resultMemorizeAll => '전체 외움 표시';

  @override
  String get resultMemorized => '외움';

  @override
  String get cardsFlipBackHint => '탭하면 앞면으로';

  @override
  String get cardsKnownLabel => '외움';

  @override
  String get cardsSpeak => '발음 듣기';

  @override
  String get testCorrectLabel => '정답';

  @override
  String get testPickAnswer => '정답을 골라 주세요';

  @override
  String testChoiceCorrect(String text) {
    return '$text · 정답';
  }

  @override
  String testLetterHint(int count, String first) {
    return '$count글자 · 첫 글자 $first';
  }

  @override
  String get testSkip => '모르겠어요';

  @override
  String get gameMatchBand => '단어와 뜻을 끌어서 이어 주세요';

  @override
  String get gameRemaining => '남은';

  @override
  String get gameScoreLabel => '점수';

  @override
  String get gameFloor => '바닥';

  @override
  String get assemblePrompt => '뜻에 맞는 단어를 완성하세요';

  @override
  String get assemblePick => '조각 고르기';

  @override
  String get assembleTrap => '함정 조각이 섞여 있어요';

  @override
  String goalRemainWords(int n) {
    return '$n단어 남음';
  }

  @override
  String goalRemainMinutes(int n) {
    return '$n분 남음';
  }

  @override
  String goalRemainSessions(int n) {
    return '$n회 남음';
  }

  @override
  String goalDayOnlyTitle(String date) {
    return '$date 목표 · 이 날만';
  }

  @override
  String get goalAddTitle => '목표 추가';

  @override
  String get goalAddHintDaily => '오늘 하고 싶은 일을 자유롭게 적어요.';

  @override
  String get goalAddHintDay => '이 날 하고 싶은 일을 자유롭게 적어요.';

  @override
  String get goalAdd => '추가';

  @override
  String recordTotal(int n) {
    return '총 $n개';
  }

  @override
  String get historyPauseSave => '기록 저장 멈추기';

  @override
  String get historyResumeSave => '기록 저장 다시 하기';

  @override
  String get historyClearTitle => '번역 기록을 모두 지울까요?';

  @override
  String get historyClearBody => '지운 기록은 되돌릴 수 없어요.';

  @override
  String historyDayToday(String date) {
    return '오늘 · $date';
  }

  @override
  String historyDayYesterday(String date) {
    return '어제 · $date';
  }

  @override
  String get goalMemorizedToday => '오늘 외운 단어';

  @override
  String get onboardingArtLangs => 'English → 한국어';

  @override
  String get onboardingArtTranslated => '가장 가까운 역이 어디예요?';

  @override
  String get onboardingArtDrag => '드래그';

  @override
  String get onboardingArtFull => '전체 화면';

  @override
  String get onboardingArtWordHint => '빌리다 · 동사';

  @override
  String get onboardingSessionsHint => '카드 · 테스트 · 게임을 끝낸 횟수';

  @override
  String get onboardingMemorizedHint => '외움으로 표시하면 세어져요';

  @override
  String get onboardingLanguageSection => '번역 언어';

  @override
  String get permissionCaptureTitle => '화면 캡처';

  @override
  String get permissionCaptureBody => '번역할 때마다 시스템 안내가 떠요';

  @override
  String get permissionCaptureAction => '안내';

  @override
  String get permissionNote =>
      '화면 캡처는 번역을 시작할 때 Android 안내 창에서 허용해요. 접근성 권한은 쓰지 않아요.';

  @override
  String get onboardingSource => '원문';

  @override
  String get onboardingTarget => '번역';

  @override
  String get captureModeRegionLong => '드래그로 지정';

  @override
  String secondsAfter(String value) {
    return '$value초 뒤';
  }

  @override
  String secondsLater(String value) {
    return '$value초 후';
  }

  @override
  String get settingsShowDelayInstantHint => '화면이 바뀌면 곧바로';

  @override
  String settingsShowDelayHint(String value) {
    return '조작이 끝나고 $value초 뒤';
  }

  @override
  String get settingsCloseManualHint => '닫을 때까지 화면을 막아요';

  @override
  String get homeWeekPickHint => '날짜를 누르면 그 주를 보여 줘요';

  @override
  String get vocabAddSentence => '예문 추가';

  @override
  String get vocabRemoveSentence => '예문 빼기';

  @override
  String get contactTitle => '문의하기';

  @override
  String get contactType => '문의 종류';

  @override
  String get contactTypeBug => '오류 신고';

  @override
  String get contactTypeQuality => '번역 품질';

  @override
  String get contactTypeIdea => '기능 제안';

  @override
  String get contactTypeOther => '기타';

  @override
  String get contactMessage => '내용';

  @override
  String get contactHint => '어떤 점이 불편했는지 알려 주세요.';

  @override
  String get contactAttachBand => '함께 보내기';

  @override
  String get contactDeviceInfo => '기기 정보';

  @override
  String get contactDeviceInfoSub => '앱 버전 · Android 버전 · 기기 모델';

  @override
  String get contactShots => '스크린샷';

  @override
  String get contactShotsAdd => '추가';

  @override
  String get contactShotsRemove => '스크린샷 빼기';

  @override
  String get contactSendHint => '메일 앱이 열려요. 거기서 보내기를 눌러야 전달돼요.';

  @override
  String get contactSend => '메일로 보내기';

  @override
  String get contactNoMailApp => '메일 앱을 찾지 못했어요.';

  @override
  String get contactReplyTo => '답장 받을 이메일 (선택)';

  @override
  String get contactReplyToHint => 'name@example.com';

  @override
  String get contactReplyToInvalid => '메일 주소를 확인해 주세요.';

  @override
  String get contactSendOnline => '보내기';

  @override
  String get contactSendOnlineHint => '앱에서 바로 보내요. 보내지 못하면 메일 앱이 열려요.';

  @override
  String get contactSending => '보내는 중…';

  @override
  String get contactSent => '문의를 보냈어요.';

  @override
  String get contactFailedOpenedMail => '전송에 실패해 메일 앱을 열었어요.';

  @override
  String get contactLimited => '오늘 보낼 수 있는 횟수를 넘었어요.';

  @override
  String get contactOpenMail => '메일 앱';

  @override
  String get contactPrivacy =>
      '보내기를 누르면 적은 내용, 붙인 사진, 답장 이메일, 기기 정보(켠 경우)를 개발자에게 전달하려고 Google Apps Script 서버로 보내고, 개발자의 메일함에 보관돼요. 사진에 개인정보가 없는지 확인해 주세요.';

  @override
  String get contactCopyAddress => '주소 복사';

  @override
  String get contactAddressCopied => '받는 주소를 복사했어요.';

  @override
  String contactShotsSub(int max) {
    return '선택 · 최대 $max장';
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
