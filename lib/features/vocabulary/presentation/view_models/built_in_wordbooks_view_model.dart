import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/built_in_wordbook.dart';
import '../../domain/usecases/built_in_wordbook_usecases.dart';
import 'wordbooks_view_model.dart';

part 'built_in_wordbooks_view_model.g.dart';

/// 받을 수 있는 기본 제공 단어장 목록 (AD-24). 받았는지 · 외운 수는 단어장 목록(`Wordbook.builtInId`)에서 본다.
@riverpod
Future<List<BuiltInWordbook>> builtInWordbooks(Ref ref) =>
    ref.watch(getBuiltInWordbooksProvider)();

/// 지금 받는 중인 기본 제공 단어장 id. 화면을 옮겨도 이어서 보이게 계속 둔다.
@Riverpod(keepAlive: true)
class BuiltInDownloads extends _$BuiltInDownloads {
  @override
  Set<String> build() => const {};

  /// 받아서 [name] 단어장으로 넣고 목록을 다시 읽는다. 이미 받는 중이면 null.
  Future<BuiltInDownloadResult?> download(String id, String name) async {
    if (state.contains(id)) return null;
    state = {...state, id};
    try {
      final result = await ref.read(downloadBuiltInWordbookProvider)(
        DownloadBuiltInWordbookParams(id, name),
      );
      if (result == BuiltInDownloadResult.done) {
        // 목록에 나타난 뒤에 "받는 중"을 끝내야 카드가 "받기"로 깜빡이지 않는다.
        ref.invalidate(wordbooksViewModelProvider);
        await ref.read(wordbooksViewModelProvider.future);
      }
      return result;
    } on Exception {
      return BuiltInDownloadResult.failed;
    } finally {
      state = {
        for (final other in state)
          if (other != id) other,
      };
    }
  }
}
