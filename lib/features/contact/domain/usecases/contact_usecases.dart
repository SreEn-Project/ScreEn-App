import '../../../../core/domain/use_case.dart';
import '../entities/inquiry.dart';
import '../repositories/contact_repository.dart';

final class PickScreenshots implements NoParamsUseCase<List<String>> {
  const PickScreenshots(this._repository);

  final ContactRepository _repository;

  @override
  Future<List<String>> call() =>
      _repository.pickScreenshots(maxInquiryScreenshots);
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
