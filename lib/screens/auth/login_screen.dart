import 'package:flutter/material.dart';

import '../../utils/auth_validators.dart';
import '../../widgets/auth/auth_form_layout.dart';
import '../../widgets/auth/password_form_field.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Prijava će biti dostupna kasnije.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      title: 'Prijava',
      switchPrompt: 'Nemate nalog?',
      switchLabel: 'Registrujte se',
      onSwitch: () => Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute(builder: (_) => const RegisterScreen()),
      ),
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Email adresa'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: validateEmail,
            ),
            const SizedBox(height: 14),
            PasswordFormField(
              label: 'Lozinka',
              validator: (value) =>
                  value == null || value.isEmpty ? 'Unesite lozinku.' : null,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _submit, child: const Text('Prijavi se')),
          ],
        ),
      ),
    );
  }
}
