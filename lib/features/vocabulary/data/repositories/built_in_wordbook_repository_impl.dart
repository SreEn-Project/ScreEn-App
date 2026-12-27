import '../../domain/entities/built_in_wordbook.dart';
import '../../domain/repositories/built_in_wordbook_repository.dart';
import '../datasources/built_in_wordbook_native_data_source.dart';
import '../mappers/built_in_wordbook_mapper.dart';

class BuiltInWordbookRepositoryImpl implements BuiltInWordbookRepository {
  const BuiltInWordbookRepositoryImpl(this._dataSource);

  final BuiltInWordbookNativeDataSource _dataSource;

  @override
  Future<List<BuiltInWordbook>> catalog() async => [
    for (final book in await _dataSource.catalog()) book.toEntity(),
  ];

  @override
  Future<BuiltInDownloadResult> download(String id, String name) async =>
      (await _dataSource.download(id, name)).toEntity();
}
