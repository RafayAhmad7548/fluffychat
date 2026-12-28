import 'package:caldav/caldav.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:matrix/matrix_api_lite/utils/logs.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContactsManager {
  CardDavClient? _cardDavClient;
  final _secureStorage = FlutterSecureStorage();
  late final SharedPreferences _sharedPrefs;

  final String _enabledAddressBooksKey = 'carddav_enabled_address_books';
  final String _serverUrlKey = 'carddav_server_url';
  final String _usernameKey = 'carddav_username';
  final String _passwordKey = 'carddav_password';

  final List<Contact> _contactList = [];

  bool get cardDAVLoggedIn => _cardDavClient != null;

  Future<void> init() async {
    try {
      _sharedPrefs = await SharedPreferences.getInstance();

      final serverUrl = await _secureStorage.read(key: _serverUrlKey);
      final username = await _secureStorage.read(key: _usernameKey);
      final password = await _secureStorage.read(key: _passwordKey);

      if (serverUrl == null || username == null || password == null) return;

      _cardDavClient = await CardDavClient.connect(
        baseUrl: serverUrl,
        username: username,
        password: password,
      );

      final enabledAddressBooks = _sharedPrefs.getStringList(_enabledAddressBooksKey) ?? [];
      final addressBooks = await getAddressBooks();
      loadContacts(addressBooks, enabledAddressBooks.toSet());
    }
    catch (e) {
      Logs().w('[ContactsManager] intiliazation failed', e);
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

    await _secureStorage.write(key: _serverUrlKey, value: serverUrl);
    await _secureStorage.write(key: _usernameKey, value: username);
    await _secureStorage.write(key: _passwordKey, value: password);
  }

  Future<List<AddressBook>> getAddressBooks() async =>
    await _cardDavClient?.getAddressBooks() ?? [];

  Future<void> loadContacts(List<AddressBook> addressBooks, Set<String> enabledAddressBooks) async {
    try {
      _contactList.clear();
      for (final book in addressBooks) {
        if (!enabledAddressBooks.contains(book.uid)) continue;
        final contacts = await _cardDavClient?.getContacts(book) ?? [];
        _contactList.addAll(contacts);
      }
    }
    catch (e) {
      Logs().w('[ContactsManager] loadContacts failed', e);
    }
  }

  void dispose() {
    _cardDavClient?.close();
  }

}
