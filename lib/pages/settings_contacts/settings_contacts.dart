import 'package:fluffychat/pages/settings_contacts/settings_contacts_view.dart';
import 'package:material_ui/material_ui.dart';

class ContactsSettings extends StatefulWidget {
  const ContactsSettings({super.key});

  @override
  State<ContactsSettings> createState() => ContactsSettingsController();
}

class ContactsSettingsController extends State<ContactsSettings> {

  @override
  Widget build(BuildContext context) => SettingsContactsView(this);
}
