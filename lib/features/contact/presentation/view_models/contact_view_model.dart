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

  /// 메일 작성 화면을 연다. 메일 앱이 없으면 false.
  Future<bool> send(String subject) => ref.read(sendInquiryProvider)((
    subject: subject,
    message: state.message,
    includeDeviceInfo: state.includeDeviceInfo,
    screenshots: state.screenshots,
  ));
}
