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
