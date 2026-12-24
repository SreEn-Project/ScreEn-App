// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'di.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(vocabularyRepository)
final vocabularyRepositoryProvider = VocabularyRepositoryProvider._();

final class VocabularyRepositoryProvider
    extends
        $FunctionalProvider<
          VocabularyRepository,
          VocabularyRepository,
          VocabularyRepository
        >
    with $Provider<VocabularyRepository> {
  VocabularyRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'vocabularyRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$vocabularyRepositoryHash();

  @$internal
  @override
  $ProviderElement<VocabularyRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  VocabularyRepository create(Ref ref) {
    return vocabularyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VocabularyRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VocabularyRepository>(value),
    );
  }
}

String _$vocabularyRepositoryHash() =>
    r'c5888ba1da91f23360e6e7bf93cc451191df8f13';

@ProviderFor(builtInWordbookRepository)
final builtInWordbookRepositoryProvider = BuiltInWordbookRepositoryProvider._();

final class BuiltInWordbookRepositoryProvider
    extends
        $FunctionalProvider<
          BuiltInWordbookRepository,
          BuiltInWordbookRepository,
          BuiltInWordbookRepository
        >
    with $Provider<BuiltInWordbookRepository> {
  BuiltInWordbookRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'builtInWordbookRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$builtInWordbookRepositoryHash();

  @$internal
  @override
  $ProviderElement<BuiltInWordbookRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BuiltInWordbookRepository create(Ref ref) {
    return builtInWordbookRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BuiltInWordbookRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BuiltInWordbookRepository>(value),
    );
  }
}

String _$builtInWordbookRepositoryHash() =>
    r'c9de1f6d0ec7abe53a798d5184aa10fef2b588ee';

@ProviderFor(getBuiltInWordbooks)
final getBuiltInWordbooksProvider = GetBuiltInWordbooksProvider._();

final class GetBuiltInWordbooksProvider
    extends
        $FunctionalProvider<
          GetBuiltInWordbooks,
          GetBuiltInWordbooks,
          GetBuiltInWordbooks
        >
    with $Provider<GetBuiltInWordbooks> {
  GetBuiltInWordbooksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getBuiltInWordbooksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getBuiltInWordbooksHash();

  @$internal
  @override
  $ProviderElement<GetBuiltInWordbooks> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetBuiltInWordbooks create(Ref ref) {
    return getBuiltInWordbooks(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetBuiltInWordbooks value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetBuiltInWordbooks>(value),
    );
  }
}

String _$getBuiltInWordbooksHash() =>
    r'fa14abb5193dca9ab992e5bcaae57c509fc77b08';

@ProviderFor(downloadBuiltInWordbook)
final downloadBuiltInWordbookProvider = DownloadBuiltInWordbookProvider._();

final class DownloadBuiltInWordbookProvider
    extends
        $FunctionalProvider<
          DownloadBuiltInWordbook,
          DownloadBuiltInWordbook,
          DownloadBuiltInWordbook
        >
    with $Provider<DownloadBuiltInWordbook> {
  DownloadBuiltInWordbookProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'downloadBuiltInWordbookProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$downloadBuiltInWordbookHash();

  @$internal
  @override
  $ProviderElement<DownloadBuiltInWordbook> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DownloadBuiltInWordbook create(Ref ref) {
    return downloadBuiltInWordbook(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DownloadBuiltInWordbook value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DownloadBuiltInWordbook>(value),
    );
  }
}

String _$downloadBuiltInWordbookHash() =>
    r'fde000ce1bdcebe4a7c6e6b52300cf2257a0d8cc';

@ProviderFor(getWordbooks)
final getWordbooksProvider = GetWordbooksProvider._();

final class GetWordbooksProvider
    extends $FunctionalProvider<GetWordbooks, GetWordbooks, GetWordbooks>
    with $Provider<GetWordbooks> {
  GetWordbooksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getWordbooksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getWordbooksHash();

  @$internal
  @override
  $ProviderElement<GetWordbooks> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetWordbooks create(Ref ref) {
    return getWordbooks(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetWordbooks value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetWordbooks>(value),
    );
  }
}

String _$getWordbooksHash() => r'541235f9460d7a2992b1f8e9f0e365c744333883';

@ProviderFor(createWordbook)
final createWordbookProvider = CreateWordbookProvider._();

final class CreateWordbookProvider
    extends $FunctionalProvider<CreateWordbook, CreateWordbook, CreateWordbook>
    with $Provider<CreateWordbook> {
  CreateWordbookProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createWordbookProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createWordbookHash();

  @$internal
  @override
  $ProviderElement<CreateWordbook> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CreateWordbook create(Ref ref) {
    return createWordbook(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateWordbook value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateWordbook>(value),
    );
  }
}

String _$createWordbookHash() => r'1ced20e0751c1b5b0c43ac8358de0683943d73f9';

@ProviderFor(renameWordbook)
final renameWordbookProvider = RenameWordbookProvider._();

final class RenameWordbookProvider
    extends $FunctionalProvider<RenameWordbook, RenameWordbook, RenameWordbook>
    with $Provider<RenameWordbook> {
  RenameWordbookProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'renameWordbookProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$renameWordbookHash();

  @$internal
  @override
  $ProviderElement<RenameWordbook> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RenameWordbook create(Ref ref) {
    return renameWordbook(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RenameWordbook value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RenameWordbook>(value),
    );
  }
}

String _$renameWordbookHash() => r'c99da5456bb7baf0712f525e01b8e907f1ae4997';

@ProviderFor(deleteWordbook)
final deleteWordbookProvider = DeleteWordbookProvider._();

final class DeleteWordbookProvider
    extends $FunctionalProvider<DeleteWordbook, DeleteWordbook, DeleteWordbook>
    with $Provider<DeleteWordbook> {
  DeleteWordbookProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteWordbookProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteWordbookHash();

  @$internal
  @override
  $ProviderElement<DeleteWordbook> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeleteWordbook create(Ref ref) {
    return deleteWordbook(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeleteWordbook value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeleteWordbook>(value),
    );
  }
}

String _$deleteWordbookHash() => r'ff9c21c46ccad0c81bf45004ddc0b9af31f2eb10';

@ProviderFor(getWords)
final getWordsProvider = GetWordsProvider._();

final class GetWordsProvider
    extends $FunctionalProvider<GetWords, GetWords, GetWords>
    with $Provider<GetWords> {
  GetWordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getWordsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getWordsHash();

  @$internal
  @override
  $ProviderElement<GetWords> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetWords create(Ref ref) {
    return getWords(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetWords value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetWords>(value),
    );
  }
}

String _$getWordsHash() => r'ea7f3d59d335db89f319330cc6dbf3c2fe30a37a';

@ProviderFor(getAllWords)
final getAllWordsProvider = GetAllWordsProvider._();

final class GetAllWordsProvider
    extends $FunctionalProvider<GetAllWords, GetAllWords, GetAllWords>
    with $Provider<GetAllWords> {
  GetAllWordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getAllWordsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getAllWordsHash();

  @$internal
  @override
  $ProviderElement<GetAllWords> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetAllWords create(Ref ref) {
    return getAllWords(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetAllWords value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetAllWords>(value),
    );
  }
}

String _$getAllWordsHash() => r'2966a87c60045e339b3926782cbd0f7611ac82f7';

@ProviderFor(getWord)
final getWordProvider = GetWordProvider._();

final class GetWordProvider
    extends $FunctionalProvider<GetWord, GetWord, GetWord>
    with $Provider<GetWord> {
  GetWordProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getWordProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getWordHash();

  @$internal
  @override
  $ProviderElement<GetWord> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetWord create(Ref ref) {
    return getWord(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetWord value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetWord>(value),
    );
  }
}

String _$getWordHash() => r'9ee5c65124aabe5d65ede37d88ad48b0b00f9df1';

@ProviderFor(moveWord)
final moveWordProvider = MoveWordProvider._();

final class MoveWordProvider
    extends $FunctionalProvider<MoveWord, MoveWord, MoveWord>
    with $Provider<MoveWord> {
  MoveWordProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'moveWordProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$moveWordHash();

  @$internal
  @override
  $ProviderElement<MoveWord> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MoveWord create(Ref ref) {
    return moveWord(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MoveWord value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MoveWord>(value),
    );
  }
}

String _$moveWordHash() => r'a2f4ab72946e776b8785c0a6bb0c3b7e5074e161';

@ProviderFor(addWordToWordbook)
final addWordToWordbookProvider = AddWordToWordbookProvider._();

final class AddWordToWordbookProvider
    extends
        $FunctionalProvider<
          AddWordToWordbook,
          AddWordToWordbook,
          AddWordToWordbook
        >
    with $Provider<AddWordToWordbook> {
  AddWordToWordbookProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addWordToWordbookProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addWordToWordbookHash();

  @$internal
  @override
  $ProviderElement<AddWordToWordbook> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AddWordToWordbook create(Ref ref) {
    return addWordToWordbook(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddWordToWordbook value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddWordToWordbook>(value),
    );
  }
}

String _$addWordToWordbookHash() => r'ccbf8070510efd5cd4d407442e8ccc744e010174';

@ProviderFor(removeWordFromWordbook)
final removeWordFromWordbookProvider = RemoveWordFromWordbookProvider._();

final class RemoveWordFromWordbookProvider
    extends
        $FunctionalProvider<
          RemoveWordFromWordbook,
          RemoveWordFromWordbook,
          RemoveWordFromWordbook
        >
    with $Provider<RemoveWordFromWordbook> {
  RemoveWordFromWordbookProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'removeWordFromWordbookProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$removeWordFromWordbookHash();

  @$internal
  @override
  $ProviderElement<RemoveWordFromWordbook> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RemoveWordFromWordbook create(Ref ref) {
    return removeWordFromWordbook(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemoveWordFromWordbook value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemoveWordFromWordbook>(value),
    );
  }
}

String _$removeWordFromWordbookHash() =>
    r'797ffb1e4e9008f30eb26bda9b5794e01039be2e';

@ProviderFor(getWordWordbookIds)
final getWordWordbookIdsProvider = GetWordWordbookIdsProvider._();

final class GetWordWordbookIdsProvider
    extends
        $FunctionalProvider<
          GetWordWordbookIds,
          GetWordWordbookIds,
          GetWordWordbookIds
        >
    with $Provider<GetWordWordbookIds> {
  GetWordWordbookIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getWordWordbookIdsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getWordWordbookIdsHash();

  @$internal
  @override
  $ProviderElement<GetWordWordbookIds> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetWordWordbookIds create(Ref ref) {
    return getWordWordbookIds(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetWordWordbookIds value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetWordWordbookIds>(value),
    );
  }
}

String _$getWordWordbookIdsHash() =>
    r'e9c1225831965fa3c18aac7ca891fd76c75c3a08';

@ProviderFor(getWordProgress)
final getWordProgressProvider = GetWordProgressProvider._();

final class GetWordProgressProvider
    extends
        $FunctionalProvider<GetWordProgress, GetWordProgress, GetWordProgress>
    with $Provider<GetWordProgress> {
  GetWordProgressProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getWordProgressProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getWordProgressHash();

  @$internal
  @override
  $ProviderElement<GetWordProgress> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetWordProgress create(Ref ref) {
    return getWordProgress(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetWordProgress value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetWordProgress>(value),
    );
  }
}

String _$getWordProgressHash() => r'2459453f95bcd0b5c9acaf7518b7af6f951387e6';

@ProviderFor(findSameWord)
final findSameWordProvider = FindSameWordProvider._();

final class FindSameWordProvider
    extends $FunctionalProvider<FindSameWord, FindSameWord, FindSameWord>
    with $Provider<FindSameWord> {
  FindSameWordProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'findSameWordProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$findSameWordHash();

  @$internal
  @override
  $ProviderElement<FindSameWord> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FindSameWord create(Ref ref) {
    return findSameWord(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FindSameWord value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FindSameWord>(value),
    );
  }
}

String _$findSameWordHash() => r'e0f5d1b905f8a496e32af571721d04e99146ad00';

@ProviderFor(addWordMeaning)
final addWordMeaningProvider = AddWordMeaningProvider._();

final class AddWordMeaningProvider
    extends $FunctionalProvider<AddWordMeaning, AddWordMeaning, AddWordMeaning>
    with $Provider<AddWordMeaning> {
  AddWordMeaningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addWordMeaningProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addWordMeaningHash();

  @$internal
  @override
  $ProviderElement<AddWordMeaning> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AddWordMeaning create(Ref ref) {
    return addWordMeaning(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddWordMeaning value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddWordMeaning>(value),
    );
  }
}

String _$addWordMeaningHash() => r'604ee84ec5a0ce195b344a116b90a4602d6d61a1';

@ProviderFor(updateWordMeaning)
final updateWordMeaningProvider = UpdateWordMeaningProvider._();

final class UpdateWordMeaningProvider
    extends
        $FunctionalProvider<
          UpdateWordMeaning,
          UpdateWordMeaning,
          UpdateWordMeaning
        >
    with $Provider<UpdateWordMeaning> {
  UpdateWordMeaningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateWordMeaningProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateWordMeaningHash();

  @$internal
  @override
  $ProviderElement<UpdateWordMeaning> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UpdateWordMeaning create(Ref ref) {
    return updateWordMeaning(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateWordMeaning value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateWordMeaning>(value),
    );
  }
}

String _$updateWordMeaningHash() => r'07727a3e9da863d917c69206c0994d25a8745d22';

@ProviderFor(deleteWordMeaning)
final deleteWordMeaningProvider = DeleteWordMeaningProvider._();

final class DeleteWordMeaningProvider
    extends
        $FunctionalProvider<
          DeleteWordMeaning,
          DeleteWordMeaning,
          DeleteWordMeaning
        >
    with $Provider<DeleteWordMeaning> {
  DeleteWordMeaningProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteWordMeaningProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteWordMeaningHash();

  @$internal
  @override
  $ProviderElement<DeleteWordMeaning> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeleteWordMeaning create(Ref ref) {
    return deleteWordMeaning(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeleteWordMeaning value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeleteWordMeaning>(value),
    );
  }
}

String _$deleteWordMeaningHash() => r'90ec1f93aafd60837eab352459c718ce00799250';

@ProviderFor(deleteWord)
final deleteWordProvider = DeleteWordProvider._();

final class DeleteWordProvider
    extends $FunctionalProvider<DeleteWord, DeleteWord, DeleteWord>
    with $Provider<DeleteWord> {
  DeleteWordProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteWordProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteWordHash();

  @$internal
  @override
  $ProviderElement<DeleteWord> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeleteWord create(Ref ref) {
    return deleteWord(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeleteWord value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeleteWord>(value),
    );
  }
}

String _$deleteWordHash() => r'6fb02d488bdf69cccf5de9d363aa3115510ab0a9';

@ProviderFor(recordWordAnswers)
final recordWordAnswersProvider = RecordWordAnswersProvider._();

final class RecordWordAnswersProvider
    extends
        $FunctionalProvider<
          RecordWordAnswers,
          RecordWordAnswers,
          RecordWordAnswers
        >
    with $Provider<RecordWordAnswers> {
  RecordWordAnswersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recordWordAnswersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recordWordAnswersHash();

  @$internal
  @override
  $ProviderElement<RecordWordAnswers> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RecordWordAnswers create(Ref ref) {
    return recordWordAnswers(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecordWordAnswers value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecordWordAnswers>(value),
    );
  }
}

String _$recordWordAnswersHash() => r'6f94d16f0a20e989288bf0a86056be42cce344ad';

@ProviderFor(setWordMemorized)
final setWordMemorizedProvider = SetWordMemorizedProvider._();

final class SetWordMemorizedProvider
    extends
        $FunctionalProvider<
          SetWordMemorized,
          SetWordMemorized,
          SetWordMemorized
        >
    with $Provider<SetWordMemorized> {
  SetWordMemorizedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setWordMemorizedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setWordMemorizedHash();

  @$internal
  @override
  $ProviderElement<SetWordMemorized> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SetWordMemorized create(Ref ref) {
    return setWordMemorized(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetWordMemorized value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetWordMemorized>(value),
    );
  }
}

String _$setWordMemorizedHash() => r'e1f2729a8b69db6067743347e3c5200f8cf21efa';

@ProviderFor(saveWord)
final saveWordProvider = SaveWordProvider._();

final class SaveWordProvider
    extends $FunctionalProvider<SaveWord, SaveWord, SaveWord>
    with $Provider<SaveWord> {
  SaveWordProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'saveWordProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$saveWordHash();

  @$internal
  @override
  $ProviderElement<SaveWord> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SaveWord create(Ref ref) {
    return saveWord(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SaveWord value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SaveWord>(value),
    );
  }
}

String _$saveWordHash() => r'05f95ee736c1fe0c3d4d163be24754547a0f98f7';

@ProviderFor(updateWord)
final updateWordProvider = UpdateWordProvider._();

final class UpdateWordProvider
    extends $FunctionalProvider<UpdateWord, UpdateWord, UpdateWord>
    with $Provider<UpdateWord> {
  UpdateWordProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateWordProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateWordHash();

  @$internal
  @override
  $ProviderElement<UpdateWord> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UpdateWord create(Ref ref) {
    return updateWord(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateWord value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateWord>(value),
    );
  }
}

String _$updateWordHash() => r'7e9f3a6ad30b080ba067d88ccf68b09d24a3ac9e';

@ProviderFor(createWordTest)
final createWordTestProvider = CreateWordTestProvider._();

final class CreateWordTestProvider
    extends $FunctionalProvider<CreateWordTest, CreateWordTest, CreateWordTest>
    with $Provider<CreateWordTest> {
  CreateWordTestProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createWordTestProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createWordTestHash();

  @$internal
  @override
  $ProviderElement<CreateWordTest> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CreateWordTest create(Ref ref) {
    return createWordTest(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateWordTest value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateWordTest>(value),
    );
  }
}

String _$createWordTestHash() => r'c5e94602b338092b74bc517d695f1e2aac6be255';

@ProviderFor(createFlashcardDeck)
final createFlashcardDeckProvider = CreateFlashcardDeckProvider._();

final class CreateFlashcardDeckProvider
    extends
        $FunctionalProvider<
          CreateFlashcardDeck,
          CreateFlashcardDeck,
          CreateFlashcardDeck
        >
    with $Provider<CreateFlashcardDeck> {
  CreateFlashcardDeckProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createFlashcardDeckProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createFlashcardDeckHash();

  @$internal
  @override
  $ProviderElement<CreateFlashcardDeck> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreateFlashcardDeck create(Ref ref) {
    return createFlashcardDeck(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateFlashcardDeck value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateFlashcardDeck>(value),
    );
  }
}

String _$createFlashcardDeckHash() =>
    r'6f6daf8e82f0d175c7ab258b141362e32d4cbc0b';

@ProviderFor(createLineMatchGame)
final createLineMatchGameProvider = CreateLineMatchGameProvider._();

final class CreateLineMatchGameProvider
    extends
        $FunctionalProvider<
          CreateLineMatchGame,
          CreateLineMatchGame,
          CreateLineMatchGame
        >
    with $Provider<CreateLineMatchGame> {
  CreateLineMatchGameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createLineMatchGameProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createLineMatchGameHash();

  @$internal
  @override
  $ProviderElement<CreateLineMatchGame> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreateLineMatchGame create(Ref ref) {
    return createLineMatchGame(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateLineMatchGame value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateLineMatchGame>(value),
    );
  }
}

String _$createLineMatchGameHash() =>
    r'a48a9ebf047293fb03474a7eff77d4a6a9b56120';

@ProviderFor(createFallingGame)
final createFallingGameProvider = CreateFallingGameProvider._();

final class CreateFallingGameProvider
    extends
        $FunctionalProvider<
          CreateFallingGame,
          CreateFallingGame,
          CreateFallingGame
        >
    with $Provider<CreateFallingGame> {
  CreateFallingGameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createFallingGameProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createFallingGameHash();

  @$internal
  @override
  $ProviderElement<CreateFallingGame> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreateFallingGame create(Ref ref) {
    return createFallingGame(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateFallingGame value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateFallingGame>(value),
    );
  }
}

String _$createFallingGameHash() => r'ea461466788d23c2b243c58c9d31d4588430802e';

@ProviderFor(createAssemblyGame)
final createAssemblyGameProvider = CreateAssemblyGameProvider._();

final class CreateAssemblyGameProvider
    extends
        $FunctionalProvider<
          CreateAssemblyGame,
          CreateAssemblyGame,
          CreateAssemblyGame
        >
    with $Provider<CreateAssemblyGame> {
  CreateAssemblyGameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createAssemblyGameProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createAssemblyGameHash();

  @$internal
  @override
  $ProviderElement<CreateAssemblyGame> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreateAssemblyGame create(Ref ref) {
    return createAssemblyGame(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateAssemblyGame value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateAssemblyGame>(value),
    );
  }
}

String _$createAssemblyGameHash() =>
    r'69cd92af5b79d8b34380b0766651359af8578b13';

@ProviderFor(getWordsOfTheDay)
final getWordsOfTheDayProvider = GetWordsOfTheDayProvider._();

final class GetWordsOfTheDayProvider
    extends
        $FunctionalProvider<
          GetWordsOfTheDay,
          GetWordsOfTheDay,
          GetWordsOfTheDay
        >
    with $Provider<GetWordsOfTheDay> {
  GetWordsOfTheDayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getWordsOfTheDayProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getWordsOfTheDayHash();

  @$internal
  @override
  $ProviderElement<GetWordsOfTheDay> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetWordsOfTheDay create(Ref ref) {
    return getWordsOfTheDay(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetWordsOfTheDay value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetWordsOfTheDay>(value),
    );
  }
}

String _$getWordsOfTheDayHash() => r'a374b5d0027050107c426ad1bb82ddb42fb6466f';

@ProviderFor(speechRepository)
final speechRepositoryProvider = SpeechRepositoryProvider._();

final class SpeechRepositoryProvider
    extends
        $FunctionalProvider<
          SpeechRepository,
          SpeechRepository,
          SpeechRepository
        >
    with $Provider<SpeechRepository> {
  SpeechRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'speechRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$speechRepositoryHash();

  @$internal
  @override
  $ProviderElement<SpeechRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SpeechRepository create(Ref ref) {
    return speechRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SpeechRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SpeechRepository>(value),
    );
  }
}

String _$speechRepositoryHash() => r'24c7109c192a609e43eb710bc6629b5f39fe9f7d';

@ProviderFor(speakText)
final speakTextProvider = SpeakTextProvider._();

final class SpeakTextProvider
    extends $FunctionalProvider<SpeakText, SpeakText, SpeakText>
    with $Provider<SpeakText> {
  SpeakTextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'speakTextProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$speakTextHash();

  @$internal
  @override
  $ProviderElement<SpeakText> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SpeakText create(Ref ref) {
    return speakText(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SpeakText value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SpeakText>(value),
    );
  }
}

String _$speakTextHash() => r'bd7294e8f60569d50674d6d167ececc68c8928ec';

@ProviderFor(updateWordbookStyle)
final updateWordbookStyleProvider = UpdateWordbookStyleProvider._();

final class UpdateWordbookStyleProvider
    extends
        $FunctionalProvider<
          UpdateWordbookStyle,
          UpdateWordbookStyle,
          UpdateWordbookStyle
        >
    with $Provider<UpdateWordbookStyle> {
  UpdateWordbookStyleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateWordbookStyleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateWordbookStyleHash();

  @$internal
  @override
  $ProviderElement<UpdateWordbookStyle> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UpdateWordbookStyle create(Ref ref) {
    return updateWordbookStyle(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateWordbookStyle value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateWordbookStyle>(value),
    );
  }
}

String _$updateWordbookStyleHash() =>
    r'a07bd1e8d3f8ef5d0a9821819370116d541ea894';

@ProviderFor(getRecentWrongWords)
final getRecentWrongWordsProvider = GetRecentWrongWordsProvider._();

final class GetRecentWrongWordsProvider
    extends
        $FunctionalProvider<
          GetRecentWrongWords,
          GetRecentWrongWords,
          GetRecentWrongWords
        >
    with $Provider<GetRecentWrongWords> {
  GetRecentWrongWordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getRecentWrongWordsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getRecentWrongWordsHash();

  @$internal
  @override
  $ProviderElement<GetRecentWrongWords> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetRecentWrongWords create(Ref ref) {
    return getRecentWrongWords(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetRecentWrongWords value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetRecentWrongWords>(value),
    );
  }
}

String _$getRecentWrongWordsHash() =>
    r'5b984fab298c9f49c5f4477eaa212d41b4cca2ff';

@ProviderFor(searchHistoryRepository)
final searchHistoryRepositoryProvider = SearchHistoryRepositoryProvider._();

final class SearchHistoryRepositoryProvider
    extends
        $FunctionalProvider<
          SearchHistoryRepository,
          SearchHistoryRepository,
          SearchHistoryRepository
        >
    with $Provider<SearchHistoryRepository> {
  SearchHistoryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchHistoryRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchHistoryRepositoryHash();

  @$internal
  @override
  $ProviderElement<SearchHistoryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SearchHistoryRepository create(Ref ref) {
    return searchHistoryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchHistoryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchHistoryRepository>(value),
    );
  }
}

String _$searchHistoryRepositoryHash() =>
    r'34c921ad9efb2bbbefe25e91626ac4219d5b1384';

@ProviderFor(getRecentSearches)
final getRecentSearchesProvider = GetRecentSearchesProvider._();

final class GetRecentSearchesProvider
    extends
        $FunctionalProvider<
          GetRecentSearches,
          GetRecentSearches,
          GetRecentSearches
        >
    with $Provider<GetRecentSearches> {
  GetRecentSearchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getRecentSearchesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getRecentSearchesHash();

  @$internal
  @override
  $ProviderElement<GetRecentSearches> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetRecentSearches create(Ref ref) {
    return getRecentSearches(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetRecentSearches value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetRecentSearches>(value),
    );
  }
}

String _$getRecentSearchesHash() => r'dfb83ca0da786be07548614e96cec1715ccdf8d6';

@ProviderFor(addRecentSearch)
final addRecentSearchProvider = AddRecentSearchProvider._();

final class AddRecentSearchProvider
    extends
        $FunctionalProvider<AddRecentSearch, AddRecentSearch, AddRecentSearch>
    with $Provider<AddRecentSearch> {
  AddRecentSearchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addRecentSearchProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addRecentSearchHash();

  @$internal
  @override
  $ProviderElement<AddRecentSearch> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AddRecentSearch create(Ref ref) {
    return addRecentSearch(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddRecentSearch value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddRecentSearch>(value),
    );
  }
}

String _$addRecentSearchHash() => r'0beaa229566d4f43338790286861fcb35321cf1c';

@ProviderFor(removeRecentSearch)
final removeRecentSearchProvider = RemoveRecentSearchProvider._();

final class RemoveRecentSearchProvider
    extends
        $FunctionalProvider<
          RemoveRecentSearch,
          RemoveRecentSearch,
          RemoveRecentSearch
        >
    with $Provider<RemoveRecentSearch> {
  RemoveRecentSearchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'removeRecentSearchProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$removeRecentSearchHash();

  @$internal
  @override
  $ProviderElement<RemoveRecentSearch> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RemoveRecentSearch create(Ref ref) {
    return removeRecentSearch(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemoveRecentSearch value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemoveRecentSearch>(value),
    );
  }
}

String _$removeRecentSearchHash() =>
    r'e1ab414c4f210a954f5b907933c56b17ea1d578d';

@ProviderFor(clearRecentSearches)
final clearRecentSearchesProvider = ClearRecentSearchesProvider._();

final class ClearRecentSearchesProvider
    extends
        $FunctionalProvider<
          ClearRecentSearches,
          ClearRecentSearches,
          ClearRecentSearches
        >
    with $Provider<ClearRecentSearches> {
  ClearRecentSearchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clearRecentSearchesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clearRecentSearchesHash();

  @$internal
  @override
  $ProviderElement<ClearRecentSearches> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ClearRecentSearches create(Ref ref) {
    return clearRecentSearches(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClearRecentSearches value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClearRecentSearches>(value),
    );
  }
}

String _$clearRecentSearchesHash() =>
    r'122ada619458d0bfc1a975676e7e227ec6c32af3';
