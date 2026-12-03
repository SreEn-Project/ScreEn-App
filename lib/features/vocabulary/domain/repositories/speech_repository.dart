/// 음성 합성 (발음 듣기). 구현은 data 계층.
abstract interface class SpeechRepository {
  Future<void> speak(String text, String languageCode);
}
