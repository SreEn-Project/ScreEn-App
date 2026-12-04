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

final class CheckOnlineInquiry implements NoParamsUseCase<bool> {
  const CheckOnlineInquiry(this._repository);

  final ContactRepository _repository;

  @override
  Future<bool> call() => _repository.canSendOnline();
}

typedef InquiryParams = ({
  String subject,
  String message,
  String replyTo,
  bool includeDeviceInfo,
  List<String> screenshots,
});

/// 문의를 앱에서 바로 보낸다. 보낼 곳이 없거나 실패하면 메일 작성 화면을 연다.
final class SendInquiry implements UseCase<InquiryDelivery, InquiryParams> {
  const SendInquiry(this._repository);

  final ContactRepository _repository;

  @override
  Future<InquiryDelivery> call(InquiryParams params) async {
    final message = params.message.trim();
    final replyTo = params.replyTo.trim();
    if (message.isEmpty || !isValidReplyEmail(replyTo)) {
      return InquiryDelivery.invalid;
    }
    final result = await _repository.sendOnline(
      Inquiry(
        subject: params.subject,
        message: message,
        replyTo: replyTo,
        includeDeviceInfo: params.includeDeviceInfo,
        screenshots: params.screenshots,
      ),
    );
    switch (result) {
      case OnlineSendResult.sent:
        return InquiryDelivery.sent;
      case OnlineSendResult.limited:
        return InquiryDelivery.limited;
      case OnlineSendResult.unavailable:
      case OnlineSendResult.failed:
        if (!await ComposeInquiryMail(_repository)(params)) {
          return InquiryDelivery.noMailApp;
        }
        return result == OnlineSendResult.failed
            ? InquiryDelivery.openedMailAfterFailure
            : InquiryDelivery.openedMail;
    }
  }
}

/// 문의를 채운 메일 작성 화면을 연다. 내용이 비었거나 메일 앱이 없으면 false.
final class ComposeInquiryMail implements UseCase<bool, InquiryParams> {
  const ComposeInquiryMail(this._repository);

  final ContactRepository _repository;

  @override
  Future<bool> call(InquiryParams params) async {
    final message = params.message.trim();
    if (message.isEmpty) return false;
    final replyTo = params.replyTo.trim();
    return _repository.compose(
      InquiryMail(
        recipient: contactEmail,
        subject: params.subject,
        // 메일을 보내는 주소와 다를 수 있어 본문에 적는다.
        body: replyTo.isEmpty ? message : '$message\n\n답장 받을 이메일: $replyTo',
        includeDeviceInfo: params.includeDeviceInfo,
        screenshots: params.screenshots,
      ),
    );
  }
}
