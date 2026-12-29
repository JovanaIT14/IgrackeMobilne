import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../constants/app_colors.dart';
import '../../constants/product_categories.dart';
import '../../models/product_model.dart';
import '../../providers/products_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/local_asset_visual.dart';
import 'admin_section_scaffold.dart';

class AddEditProductScreen extends StatefulWidget {
  const AddEditProductScreen({super.key, this.product});

  final ProductModel? product;

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _form = GlobalKey<FormState>();
  //automatsko popunjavanje forme prilikom izmjene proizvoda
  late final _title = TextEditingController(text: widget.product?.title);
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late final _price = TextEditingController(
    text: widget.product?.price.toString(),
  );
  late final _stock = TextEditingController(
    text: widget.product?.stockQuantity.toString(),
  );
  late final _age = TextEditingController(text: widget.product?.ageGroup);
  late String _imagePath = widget.product?.imagePath ?? '';
  late final _url = TextEditingController(
    text: LocalAssetVisual.isNetworkPath(_imagePath) ? _imagePath : '',
  );
  late Uint8List? _imageBytes = widget.product?.imageBytes;
  late ProductCategory? _category = ProductCategory.fromLabel(
    widget.product?.category ?? '',
  );
  late bool _featured = widget.product?.isFeatured ?? false;
  late bool _recommended = widget.product?.isRecommended ?? false;
  bool _picking = false;
  bool _photoChanged = false;
  bool? _photoLoaded;
  int _photoRevision = 0;
  String? _photoError;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _price.dispose();
    _stock.dispose();
    _age.dispose();
    _url.dispose();
    super.dispose();
  }

  void _replacePhoto(String path, Uint8List? bytes) {
    setState(() {
      _imagePath = path;
      _imageBytes = bytes;
      _photoChanged = true;
      _photoRevision++;
      _photoLoaded = null;
      _photoError = null;
    });
  }

  Future<void> _pickImage() async {
    setState(() => _picking = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted || !context.read<UserProvider>().isAdmin) return;
      if (bytes.isEmpty) {
        setState(() => _photoError = 'Fotografija se ne može učitati.');
        return;
      }
      _url.clear();
      _replacePhoto('', bytes);
    } catch (_) {
      if (mounted) {
        setState(() => _photoError = 'Fotografija se ne može učitati.');
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _photoResult(int revision, bool loaded) {
    if (!mounted || revision != _photoRevision || _photoLoaded == loaded) {
      return;
    }
    setState(() {
      _photoLoaded = loaded;
      _photoError = loaded ? null : 'Fotografija se ne može učitati.';
    });
  }

  bool get _hasPhoto => _imageBytes != null || _imagePath.isNotEmpty;
  double? _parsePrice(String input) {
    final value = input.trim().replaceAll(',', '.');
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(value)) return null;

    final price = double.tryParse(value);
    if (price == null || price <= 0 || price > 1000000) return null;
    return price;
  }

  int? get _stockValue => int.tryParse(_stock.text.trim(), radix: 10);

  void _save() {
    if (!context.read<UserProvider>().isAdmin) return;
    final valid = _form.currentState!.validate();
    if (!_hasPhoto || (_photoChanged && _photoLoaded != true)) {
      setState(() {
        if (!_hasPhoto) {
          _photoError = 'Odaberite fotografiju ili unesite njen URL.';
        } else if (_photoLoaded == false) {
          _photoError = 'Fotografija se ne može učitati.';
        } else if (_url.text.isEmpty ||
            LocalAssetVisual.isNetworkPath(_imagePath)) {
          _photoError = 'Sačekajte da se fotografija učita.';
        }
      });
      return;
    }
    if (!valid) return;

    final id = widget.product?.id;
    final product = ProductModel(
      id: id ?? '',
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category!.label,
      price: _parsePrice(_price.text)!,
      stockQuantity: _stockValue!,
      ageGroup: _age.text.trim(),
      imagePath: _imagePath,
      imageBytes: _imageBytes,
      isFeatured: _featured,
      isRecommended: _recommended,
    );

    final products = context.read<ProductsProvider>();
    final saved = id == null
        ? products.addProduct(product)
        : products.updateProduct(product);
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Proizvod nije moguće sačuvati.')),
      );
      return;
    }
    Navigator.of(context).pop(
      id == null
          ? 'Proizvod je uspješno dodat.'
          : 'Proizvod je uspješno izmijenjen.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.product == null
        ? 'Dodavanje proizvoda'
        : 'Izmjena proizvoda';
    if (!context.watch<UserProvider>().isAdmin) {
      return AdminSectionScaffold(title: title);
    }

    final revision = _photoRevision;
    return AdminSectionScaffold(
      title: title,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    _field(
                      'Naziv proizvoda',
                      _title,
                      validator: (value) =>
                          _required(value, 'Unesite naziv proizvoda.'),
                    ),
                    _field(
                      'Opis proizvoda',
                      _description,
                      lines: 3,
                      validator: (value) =>
                          _required(value, 'Unesite opis proizvoda.'),
                    ),
                    DropdownButtonFormField<ProductCategory>(
                      initialValue: _category,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Kategorija',
                      ),
                      items: [
                        for (final category in ProductCategory.values)
                          DropdownMenuItem(
                            value: category,
                            child: Text(category.label),
                          ),
                      ],
                      validator: (category) =>
                          category == null ? 'Odaberite kategoriju.' : null,
                      onChanged: (category) =>
                          setState(() => _category = category),
                    ),
                    _field(
                      'Cijena (RSD)',
                      _price,
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        if (_parsePrice(value ?? '') == null) {
                          return 'Unesite cijenu veću od 0 i do 1.000.000 RSD, sa najviše dvije decimale.';
                        }
                        return null;
                      },
                    ),
                    _field(
                      'Količina na stanju',
                      _stock,
                      keyboard: TextInputType.number,
                      validator: (_) {
                        final stock = _stockValue;
                        if (stock == null || stock < 0 || stock > 10000) {
                          return 'Unesite cijeli broj od 0 do 10.000.';
                        }
                        return null;
                      },
                    ),
                    _field(
                      'Preporučeni uzrast',
                      _age,
                      validator: (value) {
                        final age = value?.trim() ?? '';
                        if (!RegExp(r'^(0|[1-9]\d?)\+$').hasMatch(age)) {
                          return 'Unesite uzrast od 0 do 99 sa znakom +, npr. 3+.';
                        }
                        return null;
                      },
                    ),
                    Text(
                      'Fotografija proizvoda',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(
                      height: 160,
                      child: Material(
                        color: AppColors.productImageBackground,
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: LocalAssetVisual(
                          key: ValueKey(revision),
                          path:
                              _imageBytes != null ||
                                  !_photoChanged ||
                                  LocalAssetVisual.isNetworkPath(_imagePath)
                              ? _imagePath
                              : '',
                          bytes: _imageBytes,
                          fit: BoxFit.contain,
                          fallback: const Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 48,
                              color: AppColors.purple,
                            ),
                          ),
                          onLoaded: _photoChanged
                              ? () => _photoResult(revision, true)
                              : null,
                          onError: () => _photoResult(revision, false),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: _picking ? null : _pickImage,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Odaberi sa uređaja'),
                    ),
                    TextFormField(
                      controller: _url,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'URL adresa fotografije',
                      ),
                      onChanged: (value) => _replacePhoto(value.trim(), null),
                      validator: (value) {
                        final url = value?.trim() ?? '';
                        if (url.isNotEmpty &&
                            !LocalAssetVisual.isNetworkPath(url)) {
                          return 'Unesite ispravnu HTTP ili HTTPS adresu.';
                        }
                        return null;
                      },
                    ),
                    if (_photoError != null)
                      Text(
                        _photoError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Istaknuti proizvod'),
                      value: _featured,
                      onChanged: (value) => setState(() => _featured = value),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Preporučeni proizvod'),
                      value: _recommended,
                      onChanged: (value) =>
                          setState(() => _recommended = value),
                    ),
                    FilledButton(
                      onPressed: _picking ? null : _save,
                      child: const Text('Sačuvaj proizvod'),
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

  String? _required(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    int lines = 1,
    TextInputType? keyboard,
    required FormFieldValidator<String> validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: lines,
      keyboardType: keyboard,
      decoration: InputDecoration(labelText: label),
      validator: validator,
    );
  }
}
