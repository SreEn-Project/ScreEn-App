import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/bridge/translator_api.g.dart' as pigeon;
import 'data/datasources/contact_native_data_source.dart';
import 'data/repositories/contact_repository_impl.dart';
import 'domain/repositories/contact_repository.dart';
import 'domain/usecases/contact_usecases.dart';

part 'di.g.dart';

// 문의하기의 의존성 연결 (D-018). 테스트는 contactRepositoryProvider를 바꿔 끼운다.

@Riverpod(keepAlive: true)
ContactRepository contactRepository(Ref ref) =>
    ContactRepositoryImpl(ContactNativeDataSource(pigeon.ContactHostApi()));

@riverpod
PickScreenshots pickScreenshots(Ref ref) =>
    PickScreenshots(ref.watch(contactRepositoryProvider));

@riverpod
CheckOnlineInquiry checkOnlineInquiry(Ref ref) =>
    CheckOnlineInquiry(ref.watch(contactRepositoryProvider));

@riverpod
SendInquiry sendInquiry(Ref ref) =>
    SendInquiry(ref.watch(contactRepositoryProvider));

@riverpod
ComposeInquiryMail composeInquiryMail(Ref ref) =>
    ComposeInquiryMail(ref.watch(contactRepositoryProvider));
