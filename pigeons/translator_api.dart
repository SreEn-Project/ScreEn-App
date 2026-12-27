// Flutter ↔ 네이티브 통신 정의 (NA-01).
// 수정 후 재생성: dart run pigeon --input pigeons/translator_api.dart
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/core/bridge/translator_api.g.dart',
    dartOptions: DartOptions(),
    kotlinOut: 'android/app/src/main/kotlin/com/example/translation_poc_app/bridge/TranslatorApi.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'com.example.translation_poc_app.bridge',
    ),
    dartPackageName: 'translation_poc_app',
  ),
)
/// 캡처 범위 (NA-06). 1단계는 fullScreen만 동작.
enum CaptureMode { fullScreen, dragRegion, fixedRegion }

/// 결과 표시 방식 (FL-07). list = 블록별 카드, paragraph = 나누지 않고 한 문단, overlay = 원문 위에 덮기(NA-22).
enum DisplayMode { list, paragraph, overlay }

/// AI 번역 말투 (FL-11). standard = 지정하지 않음(AI가 원문에 맞춤).
enum AiTone { standard, formal, informal }

/// 포그라운드 서비스 상태 (NA-02). starting = 화면 캡처 동의 대기 중.
/// error = 시작 실패 (동의 후 서비스 시작 실패 등). 다시 시작하면 벗어난다.
enum ServiceState { stopped, starting, running, error }

/// AI 번역 용어집 한 줄 (FL-11): 원문 표현을 항상 이 번역어로 옮긴다.
class GlossaryEntry {
  GlossaryEntry({required this.source, required this.target});

  String source;
  String target;
}

/// DataStore에 저장되는 설정 (NA-16).
class AppSettings {
  AppSettings({
    required this.targetLanguage,
    required this.captureMode,
    required this.displayMode,
    required this.onboardingCompleted,
    required this.quickLanguages,
    required this.autoTranslate,
    required this.autoShowDelayMs,
    required this.hideAfterInteractionMs,
    required this.wifiOnlyModelDownload,
    required this.buttonSizeDp,
    required this.buttonOpacityPercent,
    required this.hasFixedRegion,
    required this.aiTone,
    required this.glossary,
    required this.sourceLanguage,
    required this.saveHistory,
    required this.aiTranslation,
  });

  /// BCP-47 언어 코드. 예: "ko", "en", "ja".
  String targetLanguage;
  CaptureMode captureMode;
  DisplayMode displayMode;
  bool onboardingCompleted;

  /// 플로팅 버튼 "빠른 언어" 버블에 나올 대상 언어 코드들 (사용자 편집, 순서 유지).
  List<String> quickLanguages;

  /// 자동 번역 (#23): 번역한 뒤 화면이 바뀌면 알아서 다시 번역. 기본 꺼짐.
  bool autoTranslate;

  /// 자동 번역이 새 번역을 보여 주는 시점 (ms): 조작이 끝난 뒤 이 시간 이후. 0 = 번역이 되는 대로 바로.
  int autoShowDelayMs;

  /// 사용자가 화면을 조작한 뒤 이전 번역(덮어쓰기)을 숨기기까지의 시간 (ms). 자동 번역과 무관하게 적용된다.
  /// 0 = 바로, -1 = 숨기지 않고 새 번역이 뜰 때까지 둔다.
  int hideAfterInteractionMs;

  /// 언어 모델을 Wi-Fi에서만 받는다 (FL-05). 번역 중 자동으로 받을 때도 같다.
  bool wifiOnlyModelDownload;

  /// 플로팅 버튼 원 지름 (dp, FL-07).
  int buttonSizeDp;

  /// 플로팅 버튼 불투명도 (%, FL-07). 100 = 불투명.
  int buttonOpacityPercent;

  /// 고정 영역이 저장돼 있다 (FL-08). 영역 자체는 네이티브 전용이다.
  bool hasFixedRegion;

  /// AI 번역 말투 (FL-11).
  AiTone aiTone;

  /// AI 번역 용어집 (FL-11). 입력 순서 유지.
  List<GlossaryEntry> glossary;

  /// 번역할(원문) 언어. "auto" = 자동 감지.
  String sourceLanguage;

  /// 번역 기록을 저장할지 (NA-23). 기본 켜짐.
  bool saveHistory;

  /// 온디바이스 번역 AI를 쓸지 (NA-27). 기본 꺼짐. 켜도 모델이 없거나 지원 밖 언어쌍이면 ML Kit으로 번역한다.
  bool aiTranslation;
}

/// 앱 테마. 네이티브 화면(플로팅 버튼 · 오버레이)이 같은 테마를 쓰도록 넘긴다.
enum ThemeSetting { system, light, dark }

@HostApi()
abstract class SettingsHostApi {
  @async
  void setTheme(ThemeSetting theme);

  @async
  AppSettings getSettings();

  @async
  void setTargetLanguage(String languageCode);

  @async
  void setCaptureMode(CaptureMode mode);

  @async
  void setDisplayMode(DisplayMode mode);

  @async
  void setQuickLanguages(List<String> languageCodes);

  @async
  void setAutoTranslate(bool enabled);

  @async
  void setAutoShowDelayMs(int ms);

  @async
  void setHideAfterInteractionMs(int ms);

  @async
  void setWifiOnlyModelDownload(bool enabled);

  @async
  void setButtonSizeDp(int dp);

  @async
  void setButtonOpacityPercent(int percent);

  /// 저장된 고정 영역을 지운다 (FL-08). 다음에 고정 영역 번역을 시작하면 영역을 새로 고른다.
  @async
  void resetFixedRegion();

  @async
  void setOnboardingCompleted(bool completed);

  @async
  void setAiTone(AiTone tone);

  @async
  void setSourceLanguage(String languageCode);

  @async
  void setSaveHistory(bool enabled);

  /// 온디바이스 번역 AI 켜기 · 끄기 (NA-27).
  @async
  void setAiTranslation(bool enabled);

  /// 앱 캐시 폴더 용량 (바이트).
  @async
  int getCacheBytes();

  /// 앱 캐시를 비운다. 기록 · 단어장 · 설정 · 받은 모델은 건드리지 않는다.
  @async
  void clearCache();

  /// 용어집 전체를 바꾼다 (FL-11). 네이티브가 빈 칸 · 중복 · 개수를 정리해 저장한다.
  @async
  void setGlossary(List<GlossaryEntry> entries);
}

/// 언어 모델 관리 (FL-05, NA-12). 모델의 원본은 ML Kit이 기기에 받아 둔 파일이다.
@HostApi()
abstract class ModelHostApi {
  /// 기기에 받아 둔 언어 모델의 언어 코드들.
  @async
  List<String> getDownloadedLanguages();

  /// 언어 모델을 받는다. 끝나면 돌아온다 (이미 있으면 바로). Wi-Fi 전용이라 조건이 안 맞으면 실패한다.
  /// ML Kit이 진행률을 알려 주지 않아 중간 값은 없다.
  @async
  void downloadLanguage(String languageCode, bool wifiOnly);

  @async
  void deleteLanguage(String languageCode);
}

/// 온디바이스 번역 AI 모델 상태 (NA-27).
enum AiModelPhase { notInstalled, downloading, installed, failed }

enum AiModelFailure { none, network, notEnoughSpace, wifiRequired, unknown }

class AiModelStatus {
  AiModelStatus({
    required this.phase,
    required this.downloadedBytes,
    required this.totalBytes,
    required this.failure,
    required this.supported,
    required this.configured,
    this.installedVersion,
  });

  AiModelPhase phase;

  /// 받은 바이트 (받는 중 · 이어받기 대기 중).
  int downloadedBytes;

  /// 전체 바이트. 모르면 0.
  int totalBytes;
  AiModelFailure failure;

  /// 이 기기에서 AI를 켤 수 있는가 (arm64 · RAM 기준).
  bool supported;

  /// 모델 받을 주소가 정해져 있는가. false면 받기를 시작할 수 없다.
  bool configured;

  /// 받아 둔 모델의 버전. 없으면 null.
  String? installedVersion;
}

/// 받기 확인창에 보여 줄 정보 (NA-27). 서버 manifest에서 읽어 오므로 네트워크를 쓴다.
class AiModelDownloadInfo {
  AiModelDownloadInfo({
    required this.version,
    required this.sizeBytes,
    required this.wifiConnected,
    required this.freeBytes,
    this.installedVersion,
  });

  String version;
  int sizeBytes;
  bool wifiConnected;

  /// 모델을 저장할 곳의 남은 공간.
  int freeBytes;

  /// 이미 받아 둔 모델의 버전. 없으면 null.
  String? installedVersion;
}

/// 온디바이스 번역 AI 모델 받기 · 삭제 (NA-27). 번역 중에는 받지 않고, 여기서 사용자가 시작할 때만 받는다.
@HostApi()
abstract class AiModelHostApi {
  @async
  AiModelStatus getStatus();

  /// 받기 확인창용 정보(크기 · Wi-Fi · 남은 공간). manifest를 읽지 못하면 오류를 던진다.
  @async
  AiModelDownloadInfo getDownloadInfo();

  /// 받기를 시작하거나 이어받는다. 진행은 getStatus를 다시 불러 읽는다. Wi-Fi 전용인데 조건이 안 맞으면 failed(wifiRequired).
  @async
  void startDownload(bool wifiOnly);

  /// 받기를 멈춘다. 받은 부분은 남겨 둬서 다시 시작하면 이어받는다.
  @async
  void cancelDownload();

  /// 받은 모델과 받다 만 파일을 지운다.
  @async
  void deleteModel();
}

/// 문의 메일 한 통. [recipient]가 비면 메일 앱에서 직접 넣는다.
class ContactMail {
  ContactMail({
    required this.recipient,
    required this.subject,
    required this.body,
    required this.includeDeviceInfo,
    required this.screenshots,
  });

  String recipient;
  String subject;
  String body;

  /// 본문 끝에 앱 버전 · Android 버전 · 기기 모델을 붙인다.
  bool includeDeviceInfo;

  /// [ContactHostApi.pickScreenshots]가 돌려준 파일 경로.
  List<String> screenshots;
}

/// 문의를 앱에서 바로 보낸 결과. unavailable = 보낼 주소(Apps Script 웹 앱)를 빌드에 넣지 않았다.
enum ContactOnlineResult { sent, unavailable, failed, limited }

/// 앱에서 바로 보내는 문의 한 통. 기기 정보와 사진 압축은 네이티브가 한다.
class OnlineInquiry {
  OnlineInquiry({
    required this.subject,
    required this.message,
    required this.replyTo,
    required this.includeDeviceInfo,
    required this.screenshots,
  });

  String subject;
  String message;

  /// 답장 받을 이메일. 비어 있을 수 있다.
  String replyTo;
  bool includeDeviceInfo;

  /// [ContactHostApi.pickScreenshots]가 돌려준 파일 경로.
  List<String> screenshots;
}

/// 문의하기: 이미지 고르기, 바로 보내기, 메일 앱 열기.
@HostApi()
abstract class ContactHostApi {
  /// 이 빌드에 문의를 바로 보낼 주소가 들어 있다.
  bool canSendOnline();

  /// 사진을 줄여 문의 서버(Apps Script 웹 앱)로 보낸다. 하루 보내는 횟수를 넘으면 limited.
  @async
  ContactOnlineResult sendOnline(OnlineInquiry inquiry);

  /// 사용자가 고른 이미지를 앱 캐시에 복사해 경로를 돌려준다. 취소하면 빈 목록.
  @async
  List<String> pickScreenshots(int max);

  /// 메일 작성 화면을 연다. 메일 앱이 없으면 false.
  @async
  bool composeEmail(ContactMail mail);
}

/// 발음 듣기: 기기의 음성 합성(Android TextToSpeech).
@HostApi()
abstract class SpeechHostApi {
  /// [languageTag]는 BCP-47 코드. 그 언어 음성이 없으면 기기 기본 음성으로 읽는다.
  void speak(String text, String languageTag);
}

@HostApi()
abstract class ServiceHostApi {
  ServiceState getServiceState();

  /// 화면 캡처 동의를 받고 번역 서비스를 시작한다 (NA-02, NA-04).
  /// 결과는 이벤트(ServiceStateChanged)로 온다: starting → running, 거부하면 stopped.
  void startService();

  /// 번역 서비스를 멈춘다. 알림의 "중지"와 같다.
  void stopService();
}

/// 번역 기록 한 줄 (NA-23, FL-13): 번역된 블록 하나.
class TranslationRecord {
  TranslationRecord({
    required this.id,
    required this.original,
    required this.translated,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.createdAtMs,
  });

  int id;
  String original;
  String translated;
  String sourceLanguage;
  String targetLanguage;

  /// 마지막으로 번역한 시각 (epoch ms).
  int createdAtMs;
}

/// 번역 기록 (NA-23, FL-13). 저장은 네이티브가 번역할 때 알아서 하고, Flutter는 조회 · 삭제만 한다.
@HostApi()
abstract class HistoryHostApi {
  /// 최신순. [query]는 원문 · 번역에서 찾을 글자(빈 문자열 = 전부), [sinceMs] 이후(epoch ms, 0 = 전체)만.
  @async
  List<TranslationRecord> getHistory(String query, int sinceMs, int limit);

  @async
  void deleteHistory(int id);

  @async
  void clearHistory();
}

/// 단어장 (AD-03, AD-04).
class Wordbook {
  Wordbook({
    required this.id,
    required this.name,
    required this.wordCount,
    required this.memorizedCount,
    required this.correctCount,
    required this.attemptCount,
    required this.createdAtMs,
    this.color,
    this.icon,
    this.language,
    this.lastStudiedAtMs,
    this.builtInId,
  });

  int id;
  String name;
  int wordCount;
  int memorizedCount;

  /// 단어장 안 모든 단어의 맞힌 횟수 · 푼 횟수 합 (AD-18).
  int correctCount;
  int attemptCount;
  int createdAtMs;

  /// 파스텔 색 번호 0~5 · 아이콘 이름 · 언어 코드 (AD-23). 정하지 않았으면 null.
  int? color;
  String? icon;
  String? language;

  /// 마지막으로 외우거나 틀린 시각 (내 단어장 "최근 학습순"). 학습한 적 없으면 null.
  int? lastStudiedAtMs;

  /// 기본 제공 단어장이면 [BuiltInWordbook.id], 직접 만든 것이면 null (AD-24).
  String? builtInId;
}

/// 받을 수 있는 기본 제공 단어장 (AD-24). 받으면 [Wordbook.builtInId]가 [id]인 단어장이 생긴다.
class BuiltInWordbook {
  BuiltInWordbook({
    required this.id,
    required this.language,
    required this.wordCount,
    required this.sizeBytes,
  });

  String id;
  String language;
  int wordCount;
  int sizeBytes;
}

/// 받기 결과: 끝남 · 인터넷 문제 · 파일이 잘못됨.
enum BuiltInDownloadResult { done, network, failed }

/// 기본 제공 단어장 (AD-24). 목록은 앱에 들어 있고 파일만 내려받는다.
@HostApi()
abstract class BuiltInWordbookHostApi {
  List<BuiltInWordbook> getBuiltInWordbooks();

  /// 받아서 [name] 단어장으로 넣는다. 이미 받았으면 done.
  @async
  BuiltInDownloadResult downloadBuiltInWordbook(String id, String name);
}

/// 최근 틀린 단어 (AD-23, 홈 "모르는 단어").
class WrongWord {
  WrongWord({
    required this.id,
    required this.word,
    this.pronunciation,
    this.meaning,
    required this.wrongCount,
    required this.lastWrongAtMs,
  });

  int id;
  String word;
  String? pronunciation;
  String? meaning;
  int wrongCount;
  int lastWrongAtMs;
}

/// 단어의 뜻 하나. 한 단어에 여러 개 둘 수 있다.
class WordMeaning {
  WordMeaning({
    required this.id,
    required this.meaning,
    this.contextMeaning,
    this.sentence,
    this.sourceApp,
  });

  int id;
  String meaning;
  String? contextMeaning;
  String? sentence;
  String? sourceApp;
}

/// 단어가 들어 있는 단어장 하나에서의 학습 진도.
class WordbookProgress {
  WordbookProgress({
    required this.wordbookId,
    required this.memorized,
    required this.correctCount,
    required this.attemptCount,
  });

  int wordbookId;
  bool memorized;
  int correctCount;
  int attemptCount;
}

/// 저장한 단어 (AD-03, AD-05, AD-06). [wordbookId]는 목록에서 가져온 단어장(상세에서는 들어 있는 첫 단어장).
/// [meaning] · [contextMeaning] · [sentence] · [sourceApp]은 대표 뜻(첫 뜻)이고 [meanings]가 전체다.
/// [memorized] · [correctCount] · [attemptCount]는 [wordbookId] 단어장에서의 진도다.
class VocabWord {
  VocabWord({
    required this.id,
    required this.wordbookId,
    required this.word,
    required this.meaning,
    this.pronunciation,
    this.partOfSpeech,
    this.contextMeaning,
    this.sentence,
    this.sourceApp,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.memorized,
    required this.createdAtMs,
    required this.correctCount,
    required this.attemptCount,
    required this.meanings,
  });

  int id;
  int wordbookId;
  String word;
  String meaning;
  String? pronunciation;
  String? partOfSpeech;

  /// 주변 문장 기준 문맥 뜻 (AI 엔진으로 저장했을 때만).
  String? contextMeaning;

  /// 단어를 고른 원래 문장.
  String? sentence;
  String? sourceApp;
  String sourceLanguage;
  String targetLanguage;
  bool memorized;

  /// 저장한 시각 (epoch ms).
  int createdAtMs;

  /// 테스트 · 게임에서 맞힌 횟수와 푼 횟수 (AD-18).
  int correctCount;
  int attemptCount;

  /// 모든 뜻 (대표 뜻이 맨 앞).
  List<WordMeaning> meanings;
}

/// 단어 하나를 푼 결과 (AD-18). 푼 단어장([wordbookId])의 진도에 쌓인다.
class WordAnswer {
  WordAnswer({
    required this.wordbookId,
    required this.wordId,
    required this.correct,
  });

  int wordbookId;
  int wordId;
  bool correct;
}

enum VocabSort { newest, oldest, alphabetical }

/// 앱에서 저장할 단어 한 건 (AD-03): 직접 추가 · 번역 기록에서 추가.
class VocabWordInput {
  VocabWordInput({
    required this.word,
    required this.meaning,
    this.pronunciation,
    this.partOfSpeech,
    this.contextMeaning,
    this.sentence,
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  String word;
  String meaning;
  String? pronunciation;
  String? partOfSpeech;
  String? contextMeaning;
  String? sentence;
  String sourceLanguage;
  String targetLanguage;
}

/// 단어장 관리 (AD-04 ~ AD-06). 오버레이는 저장소를 직접 부르고, 앱의 직접 추가 · 기록에서 추가는 [saveWord]로 한다.
@HostApi()
abstract class VocabularyHostApi {
  /// 만든 순서대로. 단어 수 · 외운 단어 수 포함.
  @async
  List<Wordbook> getWordbooks();

  /// 같은 이름이 이미 있으면 그 단어장을 돌려준다. 이름이 비었으면 null.
  @async
  Wordbook? createWordbook(String name);

  /// 이름이 비었거나 다른 단어장과 겹치면 false.
  @async
  bool renameWordbook(int id, String name);

  /// 안의 단어도 함께 지운다.
  @async
  void deleteWordbook(int id);

  /// [query]는 단어 · 뜻에서 찾을 글자(빈 문자열 = 전부).
  @async
  List<VocabWord> getWords(int wordbookId, String query, VocabSort sort);

  /// 단어장을 모르는 상세 화면용: 들어 있는 첫 단어장 기준으로 돌려준다.
  @async
  VocabWord? getWord(int id);

  /// 단어가 들어 있는 단어장마다의 진도 (단어장 id 순).
  @async
  List<WordbookProgress> getWordProgress(int id);

  /// 같은 단어(글자 · 언어쌍)가 이미 저장돼 있으면 돌려준다. 저장 전에 "뜻을 더할까요?"를 물을 때 쓴다.
  @async
  VocabWord? findSameWord(
    String word,
    String sourceLanguage,
    String targetLanguage,
  );

  /// 단어가 들어 있는 단어장 id (id 순). 한 단어가 여러 단어장에 들 수 있다.
  @async
  List<int> getWordWordbookIds(int id);

  /// [fromWordbookId]에서 [toWordbookId]로 옮긴다. 거기에 같은 단어가 있으면 합친다(옮기는 쪽에서만 뺀다).
  @async
  void moveWord(int id, int fromWordbookId, int toWordbookId);

  /// 단어를 다른 단어장에도 넣는다. 이미 들어 있거나 그 단어장에 같은 글자의 단어가 있으면 false.
  @async
  bool addWordToWordbook(int id, int wordbookId);

  /// 한 단어장에서만 뺀다. 마지막 단어장이었으면 단어도 지운다.
  @async
  void removeWordFromWordbook(int id, int wordbookId);

  /// 모든 단어장에서 지운다.
  @async
  void deleteWord(int id);

  /// [wordbookId] 단어장에서의 외움 표시.
  @async
  void setMemorized(int wordbookId, int id, bool memorized);

  /// 테스트 · 게임에서 푼 결과를 단어별 정답률에 쌓는다 (AD-18).
  @async
  void recordAnswers(List<WordAnswer> answers);

  /// 단어를 저장한다. 단어 · 뜻이 비어 있으면 null. 같은 단어가 이미 있으면 그 단어를 이 단어장에도 넣고,
  /// 새로운 뜻이면 뜻을 더한다. 저장한 단어의 id를 돌려준다.
  @async
  int? saveWord(int wordbookId, VocabWordInput input);

  /// 저장된 단어의 공통 부분(단어 · 발음 · 품사)과 대표 뜻(뜻 · 문맥 뜻 · 예문)을 고친다. 진도 · 저장 시각 · 언어는 유지한다.
  /// 단어 · 뜻이 비었거나 들어 있는 단어장의 다른 단어와 겹치거나 단어가 없으면 false.
  @async
  bool updateWord(int id, VocabWordInput input);

  /// 단어에 뜻을 더한다 (input의 뜻 · 문맥 뜻 · 예문만 쓴다). 비었거나 같은 뜻이 이미 있으면 false.
  @async
  bool addWordMeaning(int id, VocabWordInput input);

  /// 뜻 하나를 고친다 (뜻 · 문맥 뜻 · 예문). 비었거나 같은 단어의 다른 뜻과 겹치면 false.
  @async
  bool updateWordMeaning(int meaningId, VocabWordInput input);

  /// 뜻 하나를 지운다. 마지막 뜻이면 false.
  @async
  bool deleteWordMeaning(int meaningId);

  /// 단어장 색(0~5) · 아이콘 · 언어를 바꾼다 (AD-23).
  @async
  void updateWordbookStyle(int id, int? color, String? icon, String? language);

  /// 최근 틀린 단어 (외운 단어 제외, 최근 순) (AD-23).
  @async
  List<WrongWord> getRecentWrongWords(int limit);
}

/// 학습 목표 하나 (AD-23). kind: memorized · minutes · sessions · custom.
/// [date]가 null이면 매일 목표, 값(yyyy-MM-dd)이 있으면 그 날만의 목표.
class StudyGoal {
  StudyGoal({
    required this.id,
    required this.kind,
    this.title,
    required this.target,
    required this.enabled,
    this.date,
  });

  int id;
  String kind;
  String? title;
  int target;
  bool enabled;
  String? date;
}

/// 하루 학습 요약 (AD-23): 학습 시간(초) · 학습 횟수 · 외운 단어 수.
class StudyDay {
  StudyDay({
    required this.date,
    required this.seconds,
    required this.sessions,
    required this.memorized,
  });

  String date;
  int seconds;
  int sessions;
  int memorized;
}

/// 학습 목표 · 학습 시간 (AD-23). 날짜는 yyyy-MM-dd(기기 시간대).
@HostApi()
abstract class StudyHostApi {
  /// [date]에 적용되는 목표 (그 날의 매일 목표 + 그 날만의 목표).
  @async
  List<StudyGoal> getGoals(String date);

  /// 지금 쓰는 매일 목표 (목표 설정 화면).
  @async
  List<StudyGoal> getDailyGoals();

  /// [from]~[to] 사이에 그 날만의 목표가 있는 날짜.
  @async
  List<String> getDayGoalDates(String from, String to);

  /// [date]에 체크한 직접 체크 목표 id.
  @async
  List<int> getCheckedGoalIds(String date);

  /// [from]~[to] 날짜별 요약 (기록이 없는 날은 0).
  @async
  List<StudyDay> getStudyDays(String from, String to);

  /// 자동 집계 매일 목표의 목표치 · 켜짐을 오늘부터 바꾼다.
  @async
  void setAutoGoal(String kind, int target, bool enabled);

  /// 직접 체크 목표를 더한다. [date]가 null이면 매일. 글이 비면 -1.
  @async
  int addCustomGoal(String title, String? date);

  /// 목표를 뺀다 (매일 목표는 어제까지로 닫아 지난 기록을 남긴다).
  @async
  void removeGoal(int id);

  @async
  void setGoalChecked(int goalId, String date, bool checked);

  /// 앱을 쓴 시간(초)을 오늘에 더한다.
  @async
  void addStudyTime(int seconds);

  /// 카드 · 테스트 · 게임을 하나 끝냈다.
  @async
  void addStudySession();
}

/// 네이티브 → Flutter 이벤트. 구독 시 현재 상태를 먼저 한 번씩 보낸다.
sealed class TranslatorEvent {}

class ServiceStateChanged extends TranslatorEvent {
  ServiceStateChanged(this.state);
  ServiceState state;
}

class SettingsChanged extends TranslatorEvent {
  SettingsChanged(this.settings);
  AppSettings settings;
}

@EventChannelApi()
abstract class TranslatorEventApi {
  TranslatorEvent events();
}
