import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';
import '../../utils/auth_validators.dart';
import '../../widgets/auth/auth_form_layout.dart';
import '../../widgets/auth/password_form_field.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) return 'Potvrdite lozinku.';
    if (value != _passwordController.text) return 'Lozinke se ne podudaraju.';
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final registered = context.read<UserProvider>().register(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!registered) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Nalog sa ovom email adresom već postoji.'),
        ),
      );
      return;
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      title: 'Registracija',
      switchPrompt: 'Već imate nalog?',
      switchLabel: 'Prijavite se',
      onSwitch: () => Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      ),
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _firstNameController,
              decoration: const InputDecoration(labelText: 'Ime'),
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Unesite ime.' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _lastNameController,
              decoration: const InputDecoration(labelText: 'Prezime'),
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Unesite prezime.'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email adresa'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: validateEmail,
            ),
            const SizedBox(height: 14),
            PasswordFormField(
              label: 'Lozinka',
              controller: _passwordController,
              textInputAction: TextInputAction.next,
              validator: (value) => value == null || value.length < 6
                  ? 'Lozinka mora imati najmanje 6 znakova.'
                  : null,
            ),
            const SizedBox(height: 14),
            PasswordFormField(
              label: 'Potvrdite lozinku',
              validator: _validateConfirmation,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _submit, child: const Text('Registruj se')),
          ],
        ),
      ),
    );
  }
}
