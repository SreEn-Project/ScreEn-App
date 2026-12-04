/// 문의를 받을 메일 주소. 메일 앱의 받는 사람에 채운다. 주소는 여기 한 곳에서만 정한다.
const contactEmail = 'eum.chance.dev@gmail.com';

const maxInquiryLength = 1000;
const maxInquiryScreenshots = 3;

enum InquiryType { bug, quality, idea, other }

/// 메일 앱에 넘길 문의 한 통.
class InquiryMail {
  const InquiryMail({
    required this.recipient,
    required this.subject,
    required this.body,
    required this.includeDeviceInfo,
    required this.screenshots,
  });

  final String recipient;
  final String subject;
  final String body;

  /// 본문 끝에 앱 버전 · Android 버전 · 기기 모델을 붙인다.
  final bool includeDeviceInfo;

  /// 붙일 이미지 파일 경로.
  final List<String> screenshots;
}
