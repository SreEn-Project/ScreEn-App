import '../../../../core/bridge/translator_api.g.dart' as pigeon;

class ContactNativeDataSource {
  const ContactNativeDataSource(this._api);

  final pigeon.ContactHostApi _api;

  Future<List<String>> pickScreenshots(int max) => _api.pickScreenshots(max);

  Future<bool> composeEmail(pigeon.ContactMail mail) => _api.composeEmail(mail);
}
