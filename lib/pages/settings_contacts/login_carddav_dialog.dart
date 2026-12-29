import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/settings_contacts/settings_contacts.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LoginCardDAVDialog extends StatefulWidget {
  final ContactsSettingsController controller;

  const LoginCardDAVDialog(this.controller, {super.key});

  @override
  State<LoginCardDAVDialog> createState() => _LoginCardDAVDialogState();
}

class _LoginCardDAVDialogState extends State<LoginCardDAVDialog> {
  final _serverUrlController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _showPassword = false;

  bool _isLoading = false;

  String? _error;
  String? _serverUrlError;
  String? _usernameError;
  String? _passwordError;

  void _toggleShowPassword() => setState(() => _showPassword = !_showPassword);

  Future<void> _validateAndLogin() async {
    setState(() => _isLoading = true);

    if (_serverUrlController.text.isEmpty) {
      setState(() => _serverUrlError = L10n.of(context).pleaseEnterServerUrl);
    } else if (Uri.tryParse(_serverUrlController.text.trim()) == null) {
      setState(() => _serverUrlError = L10n.of(context).pleaseEnterAValidUrl);
    } else {
      setState(() => _serverUrlError = null);
    }
    if (_usernameController.text.isEmpty) {
      setState(() => _usernameError = L10n.of(context).pleaseEnterYourUsername);
    } else {
      setState(() => _usernameError = null);
    }
    if (_passwordController.text.isEmpty) {
      setState(() => _passwordError = L10n.of(context).pleaseEnterYourPassword);
    } else {
      setState(() => _passwordError = null);
    }

    if (_serverUrlController.text.isEmpty ||
        _usernameController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    _error = await widget.controller.loginCardDAV(
      serverUrl: _serverUrlController.text,
      username: _usernameController.text,
      password: _passwordController.text,
    );

    setState(() => _isLoading = false);
    if (_error == null && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 30),
      title: Text(L10n.of(context).login),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            TextField(
              autocorrect: false,
              autofocus: true,
              controller: _serverUrlController,
              textInputAction: TextInputAction.next,
              autofillHints: [AutofillHints.url],
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.web),
                hintText: 'https://example.com',
                errorText: _serverUrlError,
                errorStyle: const TextStyle(color: Colors.orange),
                labelText: L10n.of(context).serverUrl,
              ),
            ),
            TextField(
              autocorrect: false,
              autofocus: true,
              controller: _usernameController,
              textInputAction: TextInputAction.next,
              autofillHints: [AutofillHints.username],
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.account_box_outlined),
                errorText: _usernameError,
                errorStyle: const TextStyle(color: Colors.orange),
                hintText: 'username',
                labelText: L10n.of(context).user,
              ),
            ),
            TextField(
              autocorrect: false,
              controller: _passwordController,
              textInputAction: TextInputAction.go,
              autofillHints: [AutofillHints.password],
              obscureText: !_showPassword,
              onSubmitted: (_) => _validateAndLogin(),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_outlined),
                errorText: _passwordError,
                errorStyle: const TextStyle(color: Colors.orange),
                suffixIcon: IconButton(
                  onPressed: _toggleShowPassword,
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
                hintText: '******',
                labelText: L10n.of(context).password,
              ),
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.orange)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => context.pop(),
          style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
          child: Text(L10n.of(context).cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
          onPressed: _validateAndLogin,
          child: _isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: theme.colorScheme.onPrimary,
                    strokeWidth: 2,
                  ),
                )
              : Text(L10n.of(context).login),
          // child: controller.loading
          //     ? const LinearProgressIndicator()
          //     : Text(L10n.of(context).login),
        ),
      ],
    );
  }
}
