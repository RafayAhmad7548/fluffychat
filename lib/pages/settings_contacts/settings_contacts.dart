import 'package:caldav/caldav.dart';
import 'package:fluffychat/pages/settings_contacts/login_carddav_dialog.dart';
import 'package:fluffychat/pages/settings_contacts/settings_contacts_view.dart';
import 'package:material_ui/material_ui.dart';

class ContactsSettings extends StatefulWidget {
  const ContactsSettings({super.key});

  @override
  State<ContactsSettings> createState() => ContactsSettingsController();
}

class ContactsSettingsController extends State<ContactsSettings> {

  void startCardDAVlogin() {
    showDialog(
      context: context,
      builder: (context) {
        return LoginCardDAVDialog(this);
      }
    );
  }

  Future<void> loginCardDAV({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    final card = await CardDavClient.connect(
      baseUrl: serverUrl,
      username: username,
      password: password
    );

    final books = await card.getAddressBooks();
    final contacts = await card.getContacts(books.first);

    print(books.first.displayName);
    print(contacts.last.formattedName);

    
    print('login success');

  }

  @override
  Widget build(BuildContext context) => SettingsContactsView(this);
}
