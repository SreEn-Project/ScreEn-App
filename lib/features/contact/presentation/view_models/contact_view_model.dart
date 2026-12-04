import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../di.dart';
import '../../domain/entities/inquiry.dart';

part 'contact_view_model.g.dart';

/// 문의하기 화면의 입력 상태.
class ContactForm {
  const ContactForm({
    this.type = InquiryType.bug,
    this.message = '',
    this.includeDeviceInfo = true,
    this.screenshots = const [],
  });

  final InquiryType type;
  final String message;
  final bool includeDeviceInfo;
  final List<String> screenshots;

  bool get canSend => message.trim().isNotEmpty;

  ContactForm copyWith({
    InquiryType? type,
    String? message,
    bool? includeDeviceInfo,
    List<String>? screenshots,
  }) => ContactForm(
    type: type ?? this.type,
    message: message ?? this.message,
    includeDeviceInfo: includeDeviceInfo ?? this.includeDeviceInfo,
    screenshots: screenshots ?? this.screenshots,
  );
}

@riverpod
class ContactViewModel extends _$ContactViewModel {
  @override
  ContactForm build() => const ContactForm();

  void setType(InquiryType type) => state = state.copyWith(type: type);

  void setMessage(String message) => state = state.copyWith(message: message);

  void setIncludeDeviceInfo(bool value) =>
      state = state.copyWith(includeDeviceInfo: value);

  /// 새로 고르면 바꾼다. 고르지 않고 돌아오면 그대로 둔다.
  Future<void> pickScreenshots() async {
    final picked = await ref.read(pickScreenshotsProvider)();
    if (ref.mounted && picked.isNotEmpty) {
      state = state.copyWith(screenshots: picked);
    }
  }

  void removeScreenshots() => state = state.copyWith(screenshots: const []);

  /// 메일 작성 화면을 연다. 메일 앱이 없으면 false.
  Future<bool> send(String subject) => ref.read(sendInquiryProvider)((
    subject: subject,
    message: state.message,
    includeDeviceInfo: state.includeDeviceInfo,
    screenshots: state.screenshots,
  ));
}
