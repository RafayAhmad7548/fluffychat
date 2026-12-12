import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/settings_contacts/settings_contacts.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LoginDAVx5Dialog extends StatefulWidget {
  final ContactsSettingsController controller;

  const LoginDAVx5Dialog(this.controller, {super.key });

  @override
  State<LoginDAVx5Dialog> createState() => _LoginDAVx5DialogState();
}

class _LoginDAVx5DialogState extends State<LoginDAVx5Dialog> {

  final _serverUrlController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _showPassword = false;

  String? _passwordError;

  void _toggleShowPassword() => setState(() => _showPassword = !_showPassword);

  Future<void> _validateAndLogin() async {
    await widget.controller.loginDAVx5(
      serverUrl: _serverUrlController.text,
      username: _usernameController.text,
      password: _passwordController.text,
    );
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
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => context.pop(),
          style: TextButton.styleFrom(
            foregroundColor: theme.colorScheme.error,
          ),
          child: Text(L10n.of(context).cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
          onPressed: _validateAndLogin,
          child: Text(L10n.of(context).login),
          // child: controller.loading
          //     ? const LinearProgressIndicator()
          //     : Text(L10n.of(context).login),
        ),
      ],
    );
  }
}
