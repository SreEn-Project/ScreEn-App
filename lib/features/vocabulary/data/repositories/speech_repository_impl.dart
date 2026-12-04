import '../../domain/repositories/speech_repository.dart';
import '../datasources/speech_native_data_source.dart';

class SpeechRepositoryImpl implements SpeechRepository {
  const SpeechRepositoryImpl(this._source);

  final SpeechNativeDataSource _source;

  @override
  Future<void> speak(String text, String languageCode) =>
      _source.speak(text, languageCode);
}
