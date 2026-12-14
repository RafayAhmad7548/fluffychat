import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/settings_contacts/settings_contacts.dart';
import 'package:fluffychat/widgets/layouts/max_width_body.dart';
import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';

class SettingsContactsView extends StatelessWidget {
  final ContactsSettingsController controller;

  const SettingsContactsView(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.of(context).contacts),
        automaticallyImplyLeading: !FluffyThemes.isColumnMode(context),
        centerTitle: FluffyThemes.isColumnMode(context),
      ),
      body: MaxWidthBody(
        child: Column(
          children: [
            ListTile(
              title: Text('DAVx5'),
              subtitle: Text(L10n.of(context).addContactProviderAccount('DAVx5')),
              onTap: controller.startCardDAVlogin,
              leading: SvgPicture.asset('assets/logo/contacts/davx5.svg'),
              trailing: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Icon(Icons.chevron_right_outlined),
              ),
            ),
          ],
        )
      ),
    );
  }

}
