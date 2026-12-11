import 'package:flutter/material.dart';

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
  final _passwordController = TextEditingController();

  @override
  void dispose() {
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
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Registracija će biti dostupna kasnije.')),
      );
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
              decoration: const InputDecoration(labelText: 'Ime'),
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Unesite ime.' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Prezime'),
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Unesite prezime.'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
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
