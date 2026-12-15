import 'package:caldav/caldav.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ContactsManager {
  CardDavClient? _cardDavClient;

  Future<void> init() async {
    try {
      final secureStorage = FlutterSecureStorage();
      final serverUrl = await secureStorage.read(key: 'carddav_server_url');
      final username = await secureStorage.read(key: 'carddav_username');
      final password = await secureStorage.read(key: 'carddav_password');

      if (serverUrl == null || username == null || password == null) return;

      _cardDavClient = await CardDavClient.connect(
        baseUrl: serverUrl,
        username: username,
        password: password,
      );
    }
    catch (e) {
      return;
    }
  }

  Future<void> login({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    _cardDavClient = await CardDavClient.connect(
      baseUrl: serverUrl,
      username: username,
      password: password
    );

    final secureStorage = FlutterSecureStorage();
    await secureStorage.write(key: 'carddav_server_url', value: serverUrl);
    await secureStorage.write(key: 'carddav_username', value: username);
    await secureStorage.write(key: 'carddav_password', value: password);
  }

  void dispose() {
    _cardDavClient?.close();
  }

}
