import 'package:caldav/caldav.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NewContactBottomSheet extends StatefulWidget {
  const NewContactBottomSheet({super.key, required this.matrixID});

  final String matrixID;

  @override
  State<NewContactBottomSheet> createState() => _NewContactBottomSheetState();
}

class _NewContactBottomSheetState extends State<NewContactBottomSheet> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  late final _matrixIDController = TextEditingController(text: widget.matrixID);

  String? _nameError;
  String? _phoneError;
  String? _addressBookError;

  bool _isLoading = false;

  late final contactsManager = Matrix.of(context).contactsManager;

  List<AddressBook> _enabledAddressBooks = [];
  final String _enabledAddressBooksKey = 'carddav_enabled_address_books';

  AddressBook? _selectedAddressBook;

  @override
  void initState() {
    super.initState();
    contactsManager.addListener(_initAddressBooks);
    _initAddressBooks();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _matrixIDController.dispose();
    contactsManager.removeListener(_initAddressBooks);
    super.dispose();
  }

  Future<void> _initAddressBooks() async {
    final sharedPrefs = await SharedPreferences.getInstance();
    final enabledAddressBooks =
        sharedPrefs.getStringList(_enabledAddressBooksKey) ?? [];
    if (!mounted) return;
    setState(() {
      _enabledAddressBooks = contactsManager.addressBooks
          .where((book) => enabledAddressBooks.contains(book.uid))
          .toList();
      if (!_enabledAddressBooks.contains(_selectedAddressBook)) {
        _selectedAddressBook = _enabledAddressBooks.firstOrNull;
      }
    });
  }

  bool _isValidPhone(String value) {
    if (value.trim().isEmpty) return true;
    try {
      return PhoneNumber.parse(value.trim()).isValid();
    } catch (_) {
      return false;
    }
  }

  Future<void> _createContact() async {
    var error = false;
    setState(() => _isLoading = true);

    if (_nameController.text.isEmpty) {
      setState(() => _nameError = L10n.of(context).pleaseEnterContactName);
      error = true;
    }
    if (!_isValidPhone(_phoneController.text)) {
      setState(() => _phoneError = L10n.of(context).invalidPhoneNumber);
      error = true;
    }
    if (_selectedAddressBook == null) {
      setState(() => _addressBookError = L10n.of(context).pickAnAddressBook);
      error = true;
    }

    if (error) {
      setState(() => _isLoading = false);
      return;
    }

    setState(() {
      _nameError = null;
      _phoneError = null;
      _addressBookError = null;
    });

    final success = await contactsManager.createNewContact(
      addressBook: _selectedAddressBook!,
      name: _nameController.text,
      phoneNumber: _phoneController.text,
      matrixID: widget.matrixID,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);
    if (success) context.pop();

    final theme = Theme.of(context);
    final message = success
        ? L10n.of(context).contactCreated
        : L10n.of(context).failedToCreateContact;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: CloseButton(onPressed: () => context.pop()),
        title: Text(L10n.of(context).createNewContact),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 20,
          children: [
            TextField(
              autocorrect: false,
              autofocus: true,
              controller: _nameController,
              textInputAction: TextInputAction.next,
              autofillHints: [AutofillHints.name],
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.person_outlined),
                hintText: 'Contact Name',
                errorText: _nameError,
                errorStyle: const TextStyle(color: Colors.orange),
                labelText: L10n.of(context).name,
              ),
            ),
            TextField(
              autocorrect: false,
              controller: _phoneController,
              textInputAction: TextInputAction.go,
              autofillHints: [AutofillHints.telephoneNumber],
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.phone_outlined),
                hintText: '+920000000000',
                errorText: _phoneError,
                errorStyle: const TextStyle(color: Colors.orange),
                labelText: L10n.of(context).phoneNumberOptional,
              ),
            ),
            TextField(
              autocorrect: false,
              controller: _matrixIDController,
              enabled: false,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.alternate_email),
                labelText: L10n.of(context).matrixId,
              ),
            ),
            DropdownMenu<AddressBook>(
              initialSelection: _selectedAddressBook,
              width: double.infinity,
              label: Text(L10n.of(context).addressBook),
              expandedInsets: EdgeInsets.zero,
              inputDecorationTheme: Theme.of(context).inputDecorationTheme
                  .copyWith(errorStyle: const TextStyle(color: Colors.orange)),
              errorText: _addressBookError,
              leadingIcon: const Icon(Icons.contacts),
              dropdownMenuEntries: _enabledAddressBooks
                  .map(
                    (book) =>
                        DropdownMenuEntry(value: book, label: book.displayName),
                  )
                  .toList(),
              onSelected: (book) => _selectedAddressBook = book,
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _createContact,
                child: _isLoading
                    ? LinearProgressIndicator()
                    : Text(L10n.of(context).createNewContact),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
