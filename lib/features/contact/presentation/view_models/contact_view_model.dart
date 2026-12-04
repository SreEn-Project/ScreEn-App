import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/inquiry.dart';
import '../../domain/usecases/contact_usecases.dart';

part 'contact_view_model.g.dart';

/// 이 빌드에서 문의를 앱 안에서 바로 보낼 수 있다 (아니면 메일 앱으로 보낸다).
@riverpod
Future<bool> contactOnline(Ref ref) => ref.watch(checkOnlineInquiryProvider)();

/// 문의하기 화면의 입력 상태.
class ContactForm {
  const ContactForm({
    this.type = InquiryType.bug,
    this.message = '',
    this.replyTo = '',
    this.includeDeviceInfo = true,
    this.screenshots = const [],
    this.sending = false,
  });

  final InquiryType type;
  final String message;

  /// 답장 받을 이메일 (선택).
  final String replyTo;
  final bool includeDeviceInfo;
  final List<String> screenshots;

  /// 보내는 중. 끝날 때까지 다시 보내지 않는다.
  final bool sending;

  bool get replyToValid => isValidReplyEmail(replyTo);

  bool get canSend => !sending && message.trim().isNotEmpty && replyToValid;

  ContactForm copyWith({
    InquiryType? type,
    String? message,
    String? replyTo,
    bool? includeDeviceInfo,
    List<String>? screenshots,
    bool? sending,
  }) => ContactForm(
    type: type ?? this.type,
    message: message ?? this.message,
    replyTo: replyTo ?? this.replyTo,
    includeDeviceInfo: includeDeviceInfo ?? this.includeDeviceInfo,
    screenshots: screenshots ?? this.screenshots,
    sending: sending ?? this.sending,
  );
}

@riverpod
class ContactViewModel extends _$ContactViewModel {
  @override
  ContactForm build() => const ContactForm();

  void setType(InquiryType type) => state = state.copyWith(type: type);

  void setMessage(String message) => state = state.copyWith(message: message);

  void setReplyTo(String replyTo) => state = state.copyWith(replyTo: replyTo);

  void setIncludeDeviceInfo(bool value) =>
      state = state.copyWith(includeDeviceInfo: value);

  /// 고른 사진을 붙인 것 뒤에 더한다 (최대 [maxInquiryScreenshots]장).
  Future<void> pickScreenshots() async {
    final picked = await ref.read(pickScreenshotsProvider)(
      state.screenshots.length,
    );
    if (ref.mounted && picked.isNotEmpty) {
      state = state.copyWith(screenshots: [...state.screenshots, ...picked]);
    }
  }

  void removeScreenshot(int index) => state = state.copyWith(
    screenshots: [...state.screenshots]..removeAt(index),
  );

  /// 문의를 보낸다. 앱에서 바로 보내고, 안 되면 메일 작성 화면을 연다.
  Future<InquiryDelivery> send(String subject) async {
    if (!state.canSend) return InquiryDelivery.invalid;
    final params = _params(subject);
    state = state.copyWith(sending: true);
    try {
      return await ref.read(sendInquiryProvider)(params);
    } finally {
      if (ref.mounted) state = state.copyWith(sending: false);
    }
  }

  /// 메일 작성 화면을 연다. 메일 앱이 없으면 false.
  Future<bool> composeMail(String subject) =>
      ref.read(composeInquiryMailProvider)(_params(subject));

  InquiryParams _params(String subject) => (
    subject: subject,
    message: state.message,
    replyTo: state.replyTo,
    includeDeviceInfo: state.includeDeviceInfo,
    screenshots: state.screenshots,
  );
}
