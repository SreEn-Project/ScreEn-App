import '../../../../core/bridge/translator_api.g.dart' as pigeon;
import '../../domain/entities/inquiry.dart';
import '../../domain/repositories/contact_repository.dart';
import '../datasources/contact_native_data_source.dart';

class ContactRepositoryImpl implements ContactRepository {
  const ContactRepositoryImpl(this._dataSource);

  final ContactNativeDataSource _dataSource;

  @override
  Future<List<String>> pickScreenshots(int max) =>
      _dataSource.pickScreenshots(max);

  @override
  Future<bool> canSendOnline() => _dataSource.canSendOnline();

  @override
  Future<OnlineSendResult> sendOnline(Inquiry inquiry) async {
    try {
      final result = await _dataSource.sendOnline(
        pigeon.OnlineInquiry(
          subject: inquiry.subject,
          message: inquiry.message,
          replyTo: inquiry.replyTo,
          includeDeviceInfo: inquiry.includeDeviceInfo,
          screenshots: inquiry.screenshots,
        ),
      );
      return switch (result) {
        pigeon.ContactOnlineResult.sent => OnlineSendResult.sent,
        pigeon.ContactOnlineResult.unavailable => OnlineSendResult.unavailable,
        pigeon.ContactOnlineResult.failed => OnlineSendResult.failed,
        pigeon.ContactOnlineResult.limited => OnlineSendResult.limited,
      };
    } on Exception {
      // 네이티브에서 예기치 않게 실패해도 메일 앱으로 넘어갈 수 있게 한다.
      return OnlineSendResult.failed;
    }
  }

  @override
  Future<bool> compose(InquiryMail mail) => _dataSource.composeEmail(
    pigeon.ContactMail(
      recipient: mail.recipient,
      subject: mail.subject,
      body: mail.body,
      includeDeviceInfo: mail.includeDeviceInfo,
      screenshots: mail.screenshots,
    ),
  );
}
