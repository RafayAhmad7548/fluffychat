import 'dart:async';

import 'package:caldav/caldav.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/utils/adaptive_bottom_sheet.dart';
import 'package:fluffychat/widgets/avatar.dart';
import 'package:fluffychat/widgets/future_loading_dialog.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:fluffychat/widgets/new_contact_bottom_sheet.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SaveConntactBottomSheet extends StatefulWidget {
  const SaveConntactBottomSheet({super.key, required this.matrixID});

  final String matrixID;

  @override
  State<SaveConntactBottomSheet> createState() =>
      _SaveConntactBottomSheetState();
}

class _SaveConntactBottomSheetState extends State<SaveConntactBottomSheet> {
  late final contactsManager = Matrix.of(context).contactsManager;

  final _searchController = TextEditingController();
  Timer? _debounce;

  late final List<Contact> _allContacts = contactsManager.contactList;
  late List<Contact> _contacts = _allContacts;

  @override
  void initState() {
    super.initState();
    contactsManager.addListener(_searchCallback);
  }

  void _showNewContactSheet() {
    context.pop();
    showAdaptiveBottomSheet(
      context: context,
      builder: (context) => NewContactBottomSheet(matrixID: widget.matrixID),
    );
  }

  Future<void> _saveContact(Contact contact) async {
    final result = await showFutureLoadingDialog<bool>(
      context: context,
      future: () =>
          contactsManager.saveToExistingContact(contact, widget.matrixID),
    );
    final success = result.asValue?.value ?? false;

    if (!mounted) return;
    context.pop();

    final theme = Theme.of(context);
    final message = success
        ? L10n.of(context).contactSaved
        : L10n.of(context).failedToSaveContact;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: success ? null : theme.colorScheme.error,
        content: Text(
          message,
          style: TextStyle(color: success ? null : theme.colorScheme.onError),
        ),
      ),
    );
  }

  void _searchCallback() => _search(_searchController.text);

  void _search(String value) {
    setState(() {
      if (value.isEmpty) {
        _contacts = _allContacts;
      } else {
        final query = value.trim().toLowerCase();
        _contacts = _allContacts
            .where(
              (contact) => contact.formattedName
                  .toLowerCase()
                  .contains(query),
            )
            .toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    contactsManager.removeListener(_searchCallback);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: CloseButton(onPressed: () => context.pop()),
        title: Text(L10n.of(context).saveContact),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autocorrect: false,
              controller: _searchController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: L10n.of(context).search,
              ),
              onChanged: (value) {
                if (_debounce?.isActive ?? false) _debounce?.cancel();
                _debounce = Timer(Duration(milliseconds: 200), () {
                  _search(value);
                });
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _contacts.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return ListTile(
                    title: Text(L10n.of(context).createNewContact),
                    leading: CircleAvatar(
                      radius: Avatar.defaultSize / 2,
                      child: const Icon(Icons.person_add_alt_outlined),
                    ),
                    onTap: _showNewContactSheet,
                  );
                }
                final contact = _contacts[index - 1];
                return ListTile(
                  title: Text(contact.formattedName),
                  leading: Avatar(name: contact.formattedName),
                  onTap: () => _saveContact(contact),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
