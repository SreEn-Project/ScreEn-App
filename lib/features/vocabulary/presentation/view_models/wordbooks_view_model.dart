import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/vocabulary.dart';
import '../../domain/usecases/vocabulary_usecases.dart';

part 'wordbooks_view_model.g.dart';

/// 단어장 목록 (AD-04): 만들기 · 이름 변경 · 삭제.
/// 오버레이에서 단어를 저장해도 이 화면은 열릴 때 다시 읽는다 ([refresh]).
@riverpod
class WordbooksViewModel extends _$WordbooksViewModel {
  @override
  Future<List<Wordbook>> build() => ref.watch(getWordbooksProvider)();

  Future<void> refresh() async {
    state = AsyncData(await ref.read(getWordbooksProvider)());
  }

  /// 만들고 목록을 다시 읽는다. 이름이 비어 만들지 못하면 null.
  Future<Wordbook?> create(String name) async {
    final created = await ref.read(createWordbookProvider)(name);
    if (created != null) await refresh();
    return created;
  }

  /// 단어장 색 · 아이콘 · 언어 태그 (파스텔 0~5, AD-23).
  Future<void> saveStyle(
    int id, {
    int? color,
    String? icon,
    String? language,
  }) async {
    await ref.read(updateWordbookStyleProvider)(
      WordbookStyleParams(id, color: color, icon: icon, language: language),
    );
    await refresh();
  }

  /// 이름이 비었거나 다른 단어장과 겹치면 false.
  Future<bool> rename(int id, String name) async {
    final done = await ref.read(renameWordbookProvider)(
      RenameWordbookParams(id, name),
    );
    if (done) await refresh();
    return done;
  }

  Future<void> delete(int id) async {
    final current = state.value ?? const [];
    state = AsyncData([
      for (final book in current)
        if (book.id != id) book,
    ]);
    await ref.read(deleteWordbookProvider)(id);
  }
}

/// 직접 만든 단어장만 (내 단어장 · 단어를 저장할 곳). 기본 제공 단어장은 뺀다 (AD-24).
@riverpod
AsyncValue<List<Wordbook>> myWordbooks(Ref ref) => ref
    .watch(wordbooksViewModelProvider)
    .whenData(
      (books) => [
        for (final book in books)
          if (!book.isBuiltIn) book,
      ],
    );

/// 단어장 줄에서 넘겨 보여 줄 "단어 · 뜻" (단어장마다 최근 것 3개).
@riverpod
Future<Map<int, List<String>>> wordbookSamples(Ref ref) async {
  // 단어장 목록이 바뀌면 다시 고른다.
  ref.watch(wordbooksViewModelProvider);
  final words = await ref.read(getAllWordsProvider)(const GetAllWordsParams());
  final samples = <int, List<String>>{};
  for (final w in words) {
    for (final id in w.wordbookIds) {
      final list = samples.putIfAbsent(id, () => []);
      if (list.length < 3) list.add('${w.word} · ${w.meaning}');
    }
  }
  return samples;
}
