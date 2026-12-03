import '../../../../core/bridge/translator_api.g.dart';

/// Pigeon 음성 합성 감싸기.
class SpeechNativeDataSource {
  SpeechNativeDataSource([SpeechHostApi? api]) : _api = api ?? SpeechHostApi();

  final SpeechHostApi _api;

  Future<void> speak(String text, String languageCode) =>
      _api.speak(text, languageCode);
}
