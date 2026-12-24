import '../../../../core/domain/use_case.dart';
import '../entities/built_in_wordbook.dart';
import '../repositories/built_in_wordbook_repository.dart';

/// 받을 수 있는 기본 제공 단어장 목록 (AD-24).
final class GetBuiltInWordbooks
    implements NoParamsUseCase<List<BuiltInWordbook>> {
  const GetBuiltInWordbooks(this._repository);

  final BuiltInWordbookRepository _repository;

  @override
  Future<List<BuiltInWordbook>> call() => _repository.catalog();
}

class DownloadBuiltInWordbookParams {
  const DownloadBuiltInWordbookParams(this.id, this.name);

  final String id;

  /// 화면 언어로 된 단어장 이름.
  final String name;
}

/// 기본 제공 단어장 받기 (AD-24).
final class DownloadBuiltInWordbook
    implements UseCase<BuiltInDownloadResult, DownloadBuiltInWordbookParams> {
  const DownloadBuiltInWordbook(this._repository);

  final BuiltInWordbookRepository _repository;

  @override
  Future<BuiltInDownloadResult> call(DownloadBuiltInWordbookParams params) =>
      _repository.download(params.id, params.name);
}
