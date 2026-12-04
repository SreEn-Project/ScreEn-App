import '../../../../core/bridge/translator_api.g.dart' as pigeon;

class ContactNativeDataSource {
  const ContactNativeDataSource(this._api);

  final pigeon.ContactHostApi _api;

  Future<List<String>> pickScreenshots(int max) => _api.pickScreenshots(max);

  Future<bool> canSendOnline() => _api.canSendOnline();

  Future<pigeon.ContactOnlineResult> sendOnline(pigeon.OnlineInquiry inquiry) =>
      _api.sendOnline(inquiry);

  Future<bool> composeEmail(pigeon.ContactMail mail) => _api.composeEmail(mail);
}
