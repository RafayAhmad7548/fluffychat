import 'package:caldav/caldav.dart';
import 'package:fluffychat/pages/settings_contacts/login_carddav_dialog.dart';
import 'package:fluffychat/pages/settings_contacts/settings_contacts_view.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix_api_lite/utils/logs.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContactsSettings extends StatefulWidget {
  const ContactsSettings({super.key});

  @override
  State<ContactsSettings> createState() => ContactsSettingsController();
}

class ContactsSettingsController extends State<ContactsSettings> {
  late SharedPreferences _sharedPrefs;

  bool loading = true;

  Set<String> enabledAddressBooks = {};
  final String _enabledAddressBooksKey = 'carddav_enabled_address_books';

  late final contactsManager = Matrix.of(context).contactsManager;
  List<AddressBook> get addressBooks => contactsManager.addressBooks;

  bool get cardDAVLoggedIn => contactsManager.cardDAVLoggedIn;

  @override
  void initState() {
    super.initState();
    contactsManager.addListener(_initAsync);
    _initAsync();
  }

  Future<void> _initAsync() async {
    try {
      _sharedPrefs = await SharedPreferences.getInstance();
      if (!cardDAVLoggedIn) return;

      final enabledAddressBooksList = _sharedPrefs.getStringList(
        _enabledAddressBooksKey,
      );
      if (enabledAddressBooksList != null) {
        enabledAddressBooks = enabledAddressBooksList.toSet();
      }
    } catch (e, s) {
      Logs().w('Unable to load address books', e, s);
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  void startCardDAVlogin() {
    showDialog(
      context: context,
      builder: (context) {
        return LoginCardDAVDialog(this);
      },
    );
  }

  Future<String?> loginCardDAV({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    try {
      await contactsManager.login(
        serverUrl: serverUrl,
        username: username,
        password: password,
      );
      await _initAsync();
    } catch (e) {
      return e.toString();
    }

    return null;
  }

  void onAddressBookToggle(bool enabled, String bookUid) {
    setState(() {
      if (enabled) {
        enabledAddressBooks.add(bookUid);
      } else {
        enabledAddressBooks.remove(bookUid);
      }
    });
    _sharedPrefs.setStringList(
      _enabledAddressBooksKey,
      enabledAddressBooks.toList(),
    );
    contactsManager.loadContacts(enabledAddressBooks);
  }

  @override
  void dispose() {
    contactsManager.removeListener(_initAsync);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SettingsContactsView(this);
}
