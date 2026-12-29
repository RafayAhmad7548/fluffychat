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
      body: controller.loading
          ? Center(child: CircularProgressIndicator())
          : MaxWidthBody(
              child: Column(
                children: [
                  controller.cardDAVLoggedIn
                      ? ExpansionTile(
                          title: Text('DAVx5'),
                          subtitle: Text(
                            L10n.of(
                              context,
                            ).manageContactProviderAccount('DAVx5'),
                          ),
                          leading: SvgPicture.asset(
                            'assets/logo/contacts/davx5.svg',
                          ),
                          initiallyExpanded: true,
                          children: controller.addressBooks
                              .map(
                                (book) => SwitchListTile(
                                  title: Text(book.displayName),
                                  subtitle: book.description != null
                                      ? Text(book.description!)
                                      : null,
                                  value: controller.enabledAddressBooks
                                      .contains(book.uid),
                                  onChanged: (enabled) => controller
                                      .onAddressBookToggle(enabled, book.uid),
                                ),
                              )
                              .toList(),
                        )
                      : ListTile(
                          title: Text('DAVx5'),
                          subtitle: Text(
                            L10n.of(context).addContactProviderAccount('DAVx5'),
                          ),
                          onTap: controller.startCardDAVlogin,
                          leading: SvgPicture.asset(
                            'assets/logo/contacts/davx5.svg',
                          ),
                          trailing: const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Icon(Icons.chevron_right_outlined),
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}
