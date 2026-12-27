import '../../../../core/bridge/translator_api.g.dart' as pigeon;
import '../../domain/entities/built_in_wordbook.dart';

extension BuiltInWordbookMapper on pigeon.BuiltInWordbook {
  BuiltInWordbook toEntity() => BuiltInWordbook(
    id: id,
    language: language,
    wordCount: wordCount,
    sizeBytes: sizeBytes,
  );
}

extension BuiltInDownloadResultMapper on pigeon.BuiltInDownloadResult {
  BuiltInDownloadResult toEntity() => switch (this) {
    pigeon.BuiltInDownloadResult.done => BuiltInDownloadResult.done,
    pigeon.BuiltInDownloadResult.network => BuiltInDownloadResult.network,
    pigeon.BuiltInDownloadResult.failed => BuiltInDownloadResult.failed,
  };
}
