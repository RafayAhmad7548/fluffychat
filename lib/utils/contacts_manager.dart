import 'dart:collection';

import 'package:caldav/caldav.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:matrix/matrix_api_lite/utils/logs.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class ContactsManager {
  CardDavClient? _cardDavClient;
  final _secureStorage = FlutterSecureStorage();
  late final SharedPreferences _sharedPrefs;

  static const _vCardmatrixIDKey = 'X-MATRIX-ID';

  final String _enabledAddressBooksKey = 'carddav_enabled_address_books';
  final String _serverUrlKey = 'carddav_server_url';
  final String _usernameKey = 'carddav_username';
  final String _passwordKey = 'carddav_password';

  final List<Contact> _contactList = [];
  List<Contact> get contactList => UnmodifiableListView(_contactList);

  final List<AddressBook> _addressBooks = [];
  List<AddressBook> get addressBooks => UnmodifiableListView(_addressBooks);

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
      await loadAddressBooks();
      await loadContacts(enabledAddressBooks.toSet());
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

  Future<void> loadAddressBooks() async {
    try {
      final books = await _cardDavClient?.getAddressBooks() ?? [];
      _addressBooks.clear();
      _addressBooks.addAll(books);
    }
    catch (e) {
      Logs().w('[ContactsManager] loadAddressBooks failed', e);
    }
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
    }
    catch (e) {
      Logs().w('[ContactsManager] loadContacts failed', e);
    }
  }

  bool isContactSaved(String matrixID) => _contactList.any(
    (contact) => contact.extraProperties.any(
      (property) => 
        property.name == _vCardmatrixIDKey && property.value == matrixID
    ),
  );

  Future<bool> createNewContact({
    required AddressBook addressBook,
    required String name,
    required String phoneNumber,
    required String matrixID,
  }) async {
    try {
      final contact = Contact(
        uid: const Uuid().v4(),
        addressBookId: addressBook.uid,
        formattedName: name,
        phones: phoneNumber.isNotEmpty ? [
          VCardTypedValue(value: phoneNumber),
        ] : const [],
        extraProperties: [
          VCardRawProperty(name: _vCardmatrixIDKey, value: matrixID),
        ]
      );
      await _cardDavClient?.createContact(addressBook, contact);
      _contactList.add(contact);

      return true;
    }
    catch (e) {
      Logs().w('[ContactsManager] creating new contact failed', e);
      return false;
    }
  }

  Future<bool> saveToExistingContact(Contact contact, String matrixID) async {
    try {
      final updatedContact = contact.copyWith(
        extraProperties: [
          ...contact.extraProperties,
          VCardRawProperty(
            name: _vCardmatrixIDKey,
            value: matrixID,
          ),
        ]
      );
      await _cardDavClient?.updateContact(updatedContact);
      final index = _contactList.indexWhere((c) => c.uid == contact.uid);
      if (index != -1) _contactList[index] = updatedContact;
      return true;
    }
    catch (e) {
      Logs().w('[ContactsManager] saving to existing contact failed', e);
      return false;
    }
  }

  String? getContactDisplayname(String matrixID) {
    final contacts = _contactList.where(
      (contact) => contact.extraProperties.any(
        (property) => property.name == _vCardmatrixIDKey && property.value == matrixID
      )
    );
    return contacts.firstOrNull?.formattedName;
  }

  void dispose() {
    _cardDavClient?.close();
  }

}
