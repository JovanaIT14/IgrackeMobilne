import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/products_provider.dart';
import '../providers/user_provider.dart';
import '../utils/price_formatter.dart';
import '../widgets/card_payment_form.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const _invalidCardDetails = 'Provjerite podatke kartice.';

  final _formKey = GlobalKey<FormState>();
  final _cardFormKey = GlobalKey<FormState>();
  PaymentMethod _paymentMethod = PaymentMethod.cashOnDelivery;
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _postalCode = TextEditingController();
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().currentUser;
    _firstName.text = user?.firstName ?? '';
    _lastName.text = user?.lastName ?? '';
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _address.dispose();
    _city.dispose();
    _postalCode.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Popunite ovo polje.';
    return null;
  }

  String? _validatePhone(String? value) {
    final requiredError = _required(value);
    if (requiredError != null) return requiredError;
    final phone = value!.trim();
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^\+?[0-9 ().-]+$').hasMatch(phone) ||
        digits.length < 6 ||
        digits.length > 15) {
      return 'Unesite ispravan broj telefona.';
    }
    return null;
  }

  String? _validatePostalCode(String? value) {
    final requiredError = _required(value);
    if (requiredError != null) return requiredError;
    if (!RegExp(r'^\d+$').hasMatch(value!.trim())) {
      return 'Poštanski broj mora sadržati samo cifre.';
    }
    return null;
  }

  String? _simulateCardPayment() {
    if (_cardFormKey.currentState?.validate() != true) {
      return _invalidCardDetails;
    }
    _cardFormKey.currentState?.reset();
    return null;
  }

  void _changePaymentMethod(PaymentMethod? method) {
    if (method == null || method == _paymentMethod) return;
    setState(() => _paymentMethod = method);
  }

  Future<void> _submit() async {
    if (_submitted || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final paidByCard = _paymentMethod == PaymentMethod.card;
    final error = context.read<OrdersProvider>().placeOrder(
      firstName: _firstName.text,
      lastName: _lastName.text,
      phone: _phone.text,
      address: _address.text,
      city: _city.text,
      postalCode: _postalCode.text,
      paymentMethod: _paymentMethod,
      simulatePayment: paidByCard ? _simulateCardPayment : null,
    );
    if (error != null) {
      if (error == _invalidCardDetails) {
        final cardForm = _cardFormKey.currentContext;
        if (cardForm != null) await Scrollable.ensureVisible(cardForm);
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    setState(() => _submitted = true);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          icon: const Icon(
            Icons.check_circle_outline,
            color: AppColors.successText,
            size: 40,
          ),
          title: const Text(
            'Narudžbina je uspješno kreirana.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('U redu'),
            ),
          ],
        ),
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final cart = context.watch<CartProvider>();
    final products = context.watch<ProductsProvider>();
    final theme = Theme.of(context);
    final summary = <Widget>[];

    for (final item in cart.items) {
      final product = products.findById(item.productId);
      summary.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                '${item.quantity} × ${product?.title ?? 'Nedostupan proizvod'}',
              ),
              if (product != null)
                Text(formatPrice(product.price * item.quantity)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Naručivanje')),
      body: SafeArea(
        child: _submitted
            ? const SizedBox.shrink()
            : user?.role != UserRole.customer || cart.items.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Za naručivanje su potrebni prijava kupca i popunjena korpa.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Podaci za isporuku',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 14),
                          _field('Ime', _firstName),
                          _field('Prezime', _lastName),
                          _field(
                            'Broj telefona',
                            _phone,
                            type: TextInputType.phone,
                            validator: _validatePhone,
                          ),
                          _field(
                            'Adresa (ulica i broj)',
                            _address,
                            type: TextInputType.streetAddress,
                          ),
                          _field('Grad', _city),
                          _field(
                            'Poštanski broj',
                            _postalCode,
                            type: TextInputType.number,
                            validator: _validatePostalCode,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Način plaćanja',
                            style: theme.textTheme.titleMedium,
                          ),
                          RadioGroup<PaymentMethod>(
                            groupValue: _paymentMethod,
                            onChanged: _changePaymentMethod,
                            child: Column(
                              children: [
                                for (final method in PaymentMethod.values)
                                  RadioListTile<PaymentMethod>(
                                    value: method,
                                    title: Text(method.label),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                              ],
                            ),
                          ),
                          if (_paymentMethod == PaymentMethod.card)
                            CardPaymentForm(formKey: _cardFormKey),
                          const SizedBox(height: 20),
                          Text(
                            'Pregled narudžbine',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 10),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ...summary,
                                  const Divider(),
                                  Text(
                                    'Ukupno: ${formatPrice(cart.totalPrice)}',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _submit,
                            child: Text(
                              _paymentMethod == PaymentMethod.card
                                  ? 'Plati i potvrdi narudžbinu'
                                  : 'Potvrdi narudžbinu',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
    FormFieldValidator<String>? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: type,
        validator: validator ?? _required,
      ),
    );
  }
}
