import '../../../../core/domain/use_case.dart';
import '../entities/inquiry.dart';
import '../repositories/contact_repository.dart';

final class PickScreenshots implements UseCase<List<String>, int> {
  const PickScreenshots(this._repository);

  final ContactRepository _repository;

  /// 이미 붙인 [attached]장 뒤에 더할 사진을 고른다. 남은 자리만큼만 돌려준다.
  @override
  Future<List<String>> call(int attached) async {
    final room = maxInquiryScreenshots - attached;
    if (room <= 0) return const [];
    final picked = await _repository.pickScreenshots(room);
    return picked.take(room).toList();
  }
}

typedef InquiryParams = ({
  String subject,
  String message,
  bool includeDeviceInfo,
  List<String> screenshots,
});

/// 문의를 메일 앱으로 보낸다. 내용이 비었거나 메일 앱이 없으면 false.
final class SendInquiry implements UseCase<bool, InquiryParams> {
  const SendInquiry(this._repository);

  final ContactRepository _repository;

  @override
  Future<bool> call(InquiryParams params) async {
    final message = params.message.trim();
    if (message.isEmpty) return false;
    return _repository.compose(
      InquiryMail(
        recipient: contactEmail,
        subject: params.subject,
        body: message,
        includeDeviceInfo: params.includeDeviceInfo,
        screenshots: params.screenshots,
      ),
    );
  }
}
