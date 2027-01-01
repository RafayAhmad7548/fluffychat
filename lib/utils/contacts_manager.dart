import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:caldav/caldav.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:matrix/matrix_api_lite/utils/logs.dart';
import 'package:path_provider/path_provider.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synchronized/synchronized.dart';
import 'package:uuid/uuid.dart';

class ContactsManager extends ChangeNotifier {
  CardDavClient? _cardDavClient;
  final _secureStorage = FlutterSecureStorage();
  late final SharedPreferences _sharedPrefs;

  static const _vCardmatrixIDKey = 'X-MATRIX-ID';

  final String _enabledAddressBooksKey = 'carddav_enabled_address_books';
  final String _serverUrlKey = 'carddav_server_url';
  final String _usernameKey = 'carddav_username';
  final String _passwordKey = 'carddav_password';

  final Map<String, String> _contactLookup = {};
  final _saveLock = Lock();

  final List<Contact> _contactList = [];
  List<Contact> get contactList => UnmodifiableListView(_contactList);

  final List<AddressBook> _addressBooks = [];
  List<AddressBook> get addressBooks => UnmodifiableListView(_addressBooks);

  bool get cardDAVLoggedIn => _cardDavClient != null;

  late final cacheReady = _loadContactLookupMapFromFile();

  Future<void> init() async {
    try {
      await cacheReady;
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
      notifyListeners();

      final enabledAddressBooks =
          _sharedPrefs.getStringList(_enabledAddressBooksKey) ?? [];
      await _loadAddressBooks();
      await loadContacts(enabledAddressBooks.toSet());
    } catch (e) {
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
      password: password,
    );
    notifyListeners();

    await _secureStorage.write(key: _serverUrlKey, value: serverUrl);
    await _secureStorage.write(key: _usernameKey, value: username);
    await _secureStorage.write(key: _passwordKey, value: password);

    final enabledAddressBooks =
        _sharedPrefs.getStringList(_enabledAddressBooksKey) ?? [];
    await _loadAddressBooks();
    await loadContacts(enabledAddressBooks.toSet());
  }

  Future<void> _loadAddressBooks() async {
    final books = await _cardDavClient?.getAddressBooks() ?? [];
    _addressBooks
      ..clear()
      ..addAll(books);
    notifyListeners();
  }

  Future<void> loadContacts(Set<String> enabledAddressBooks) async {
    try {
      final contacts = <Contact>[];
      for (final book in addressBooks) {
        if (!enabledAddressBooks.contains(book.uid)) continue;
        final bookContacts = await _cardDavClient?.getContacts(book) ?? [];
        contacts.addAll(bookContacts);
      }
      _contactList.clear();
      _contactList.addAll(contacts);

      _loadContactLookupMap();
    } catch (e) {
      Logs().w('[ContactsManager] loadContacts failed', e);
    }
  }

  void _loadContactLookupMap() {
    _contactLookup.clear();
    for (final contact in _contactList) {
      final matrixIDKeys = contact.extraProperties
          .where((property) => property.name == _vCardmatrixIDKey)
          .map((property) => property.value);
      for (final matrixID in matrixIDKeys) {
        _contactLookup.putIfAbsent(matrixID, () => contact.formattedName);
      }
      if (matrixIDKeys.isNotEmpty) continue;

      for (final phone in contact.phones) {
        try {
          final phoneKey = PhoneNumber.parse(
            phone.value,
            callerCountry: IsoCode.PK,
          );
          if (!phoneKey.isValid()) continue;
          _contactLookup.putIfAbsent(
            phoneKey.international,
            () => contact.formattedName,
          );
        } on PhoneNumberException {
          Logs().w(
            '[ContactsManager] phone number parsing failed, skipping phone no',
          );
          continue;
        }
      }
    }
    notifyListeners();
    _saveContactLookupMap();
  }

  Future<void> _loadContactLookupMapFromFile() async {
    try {
      final dir = await getApplicationSupportDirectory();
      final path = '${dir.path}/contact_lookup.json';
      final file = File(path);

      if (!await file.exists()) return;
      final jsonString = await file.readAsString();
      final decoded = Map<String, String>.from(jsonDecode(jsonString));
      _contactLookup
        ..clear()
        ..addAll(decoded);
      notifyListeners();
    } catch (e) {
      Logs().w(
        '[ContactsManager] failed to load contact lookup map from disk',
        e,
      );
    }
  }

  Future<void> _saveContactLookupMap() => _saveLock.synchronized(() async {
    try {
      final dir = await getApplicationSupportDirectory();
      final path = '${dir.path}/contact_lookup.json';
      final pathNew = '${dir.path}/contact_lookup_new.json';
      final fileNew = File(pathNew);
      final jsonString = jsonEncode(_contactLookup);

      await fileNew.writeAsString(jsonString, flush: true);
      await fileNew.rename(path);
    } catch (e) {
      Logs().w(
        '[ContactsManager] failed to save contact lookup map to disk',
        e,
      );
    }
  });

  bool isContactSaved(String matrixIDOrPhone) =>
      _contactLookup.containsKey(matrixIDOrPhone);

  Future<bool> createNewContact({
    required AddressBook addressBook,
    required String name,
    required String phoneNumber,
    required String matrixID,
  }) async {
    if (_cardDavClient == null) return false;
    try {
      final contact = Contact(
        uid: const Uuid().v4(),
        addressBookId: addressBook.uid,
        formattedName: name,
        phones: phoneNumber.isNotEmpty
            ? [VCardTypedValue(value: phoneNumber)]
            : const [],
        extraProperties: [
          VCardRawProperty(name: _vCardmatrixIDKey, value: matrixID),
        ],
      );
      final updatedContact = await _cardDavClient?.createContact(
        addressBook,
        contact,
      );
      _contactList.add(updatedContact!);
      _contactLookup.putIfAbsent(matrixID, () => contact.formattedName);
      notifyListeners();
      _saveContactLookupMap();

      return true;
    } catch (e) {
      Logs().w('[ContactsManager] creating new contact failed', e);
      return false;
    }
  }

  Future<bool> saveToExistingContact(Contact contact, String matrixID) async {
    if (_cardDavClient == null) return false;
    try {
      final updatedContact = contact.copyWith(
        extraProperties: [
          ...contact.extraProperties,
          VCardRawProperty(name: _vCardmatrixIDKey, value: matrixID),
        ],
      );
      final updatedServerContact = await _cardDavClient!.updateContact(
        updatedContact,
      );
      final index = _contactList.indexWhere(
        (c) => c.uid == contact.uid && c.addressBookId == contact.addressBookId,
      );
      if (index != -1) {
        _contactList[index] = updatedServerContact;
        _loadContactLookupMap();
      }

      return true;
    } catch (e) {
      Logs().w('[ContactsManager] saving to existing contact failed', e);
      return false;
    }
  }

  String? getContactDisplayname(String matrixIDOrPhone) =>
      _contactLookup[matrixIDOrPhone];

  @override
  void dispose() {
    _cardDavClient?.close();
    super.dispose();
  }
}
