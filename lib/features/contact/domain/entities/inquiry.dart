/// 문의를 받을 메일 주소. 메일 앱의 받는 사람에 채운다. 주소는 여기 한 곳에서만 정한다.
const contactEmail = 'eum.chance.dev@gmail.com';

const maxInquiryLength = 1000;
const maxInquiryScreenshots = 3;
const maxReplyEmailLength = 254;

enum InquiryType { bug, quality, idea, other }

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// 답장 받을 이메일은 선택이다: 비었거나 메일 주소 모양이면 된다.
bool isValidReplyEmail(String value) {
  final email = value.trim();
  return email.isEmpty ||
      (email.length <= maxReplyEmailLength && _email.hasMatch(email));
}

/// 앱에서 바로 보낸 결과. [unavailable]은 이 빌드에 보낼 곳이 없는 것이다.
enum OnlineSendResult { sent, unavailable, failed, limited }

/// 문의 보내기가 끝난 모습.
enum InquiryDelivery {
  /// 앱에서 바로 보냈다.
  sent,

  /// 바로 보낼 곳이 없어 메일 작성 화면을 열었다.
  openedMail,

  /// 바로 보내지 못해 메일 작성 화면을 열었다.
  openedMailAfterFailure,

  /// 메일 앱도 없다.
  noMailApp,

  /// 오늘 바로 보낼 수 있는 횟수를 넘었다.
  limited,

  /// 내용이 비었거나 답장 이메일이 잘못됐다.
  invalid,
}

/// 앱에서 바로 보낼 문의 한 통.
class Inquiry {
  const Inquiry({
    required this.subject,
    required this.message,
    required this.replyTo,
    required this.includeDeviceInfo,
    required this.screenshots,
  });

  final String subject;
  final String message;

  /// 답장 받을 이메일 (비어 있을 수 있다).
  final String replyTo;

  /// 앱 버전 · Android 버전 · 기기 모델을 함께 보낸다.
  final bool includeDeviceInfo;

  /// 붙일 이미지 파일 경로.
  final List<String> screenshots;
}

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
