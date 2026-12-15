import 'package:fluffychat/pages/settings_contacts/login_carddav_dialog.dart';
import 'package:fluffychat/pages/settings_contacts/settings_contacts_view.dart';
import 'package:fluffychat/widgets/matrix.dart';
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

  Future<String?> loginCardDAV({
    required String serverUrl,
    required String username,
    required String password,
  }) async {
    try {
      await Matrix.of(context).contactsManager.login(
        serverUrl: serverUrl,
        username: username,
        password: password,
      );
    }
    catch (e) {
      return e.toString();
    }

    return null;
  }

  @override
  Widget build(BuildContext context) => SettingsContactsView(this);
}
