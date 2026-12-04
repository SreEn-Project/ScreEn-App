import '../entities/inquiry.dart';

abstract interface class ContactRepository {
  /// 사용자가 고른 이미지의 파일 경로 (최대 [max]장). 고르지 않으면 빈 목록.
  Future<List<String>> pickScreenshots(int max);

  /// 내용을 채운 메일 작성 화면을 연다. 메일 앱이 없으면 false.
  Future<bool> compose(InquiryMail mail);
}
