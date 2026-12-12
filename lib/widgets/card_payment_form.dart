import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CardPaymentForm extends StatelessWidget {
  const CardPaymentForm({super.key, required this.formKey});

  final GlobalKey<FormState> formKey;
  String? _validateExpiry(String? value) {
    final expiry = value?.trim() ?? '';
    if (!RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(expiry)) {
      return 'Unesite datum u formatu MM/YY.';
    }
    final month = int.parse(expiry.substring(0, 2));
    final year = 2000 + int.parse(expiry.substring(3));
    final now = DateTime.now();
    if (year < now.year || (year == now.year && month < now.month)) {
      return 'Kartica je istekla.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final expiryField = TextFormField(
      decoration: const InputDecoration(
        labelText: 'Datum isteka (MM/YY)',
        prefixIcon: Icon(Icons.calendar_today_outlined),
      ),
      keyboardType: TextInputType.datetime,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9/]'))],
      validator: _validateExpiry,
    );
    final cvvField = TextFormField(
      decoration: const InputDecoration(
        labelText: 'CVV',
        prefixIcon: Icon(Icons.lock_outline),
      ),
      keyboardType: TextInputType.number,
      obscureText: true,
      enableSuggestions: false,
      autocorrect: false,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (!RegExp(r'^\d{3}$').hasMatch(value ?? '')) {
          return 'CVV mora imati 3 cifre.';
        }
        return null;
      },
    );

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Ime i prezime vlasnika kartice',
              prefixIcon: Icon(Icons.person_outline),
            ),
            textCapitalization: TextCapitalization.words,
            autocorrect: false,
            enableSuggestions: false,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Unesite ime i prezime vlasnika.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Broj kartice',
              prefixIcon: Icon(Icons.credit_card),
            ),
            keyboardType: TextInputType.number,
            autocorrect: false,
            enableSuggestions: false,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
            ],
            validator: (value) {
              if (!RegExp(r'^\d{16}$')
                  .hasMatch(value?.replaceAll(' ', '') ?? '')) {
                return 'Broj kartice mora imati 16 cifara.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 480) {
                return Column(
                  children: [expiryField, const SizedBox(height: 12), cvvField],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: expiryField),
                  const SizedBox(width: 12),
                  Expanded(flex: 2, child: cvvField),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
