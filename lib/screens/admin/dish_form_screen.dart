import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/dish.dart';
import '../../providers/dish_provider.dart';
import '../../services/admin_service.dart';
import '../auth/auth_widgets.dart';

class DishFormScreen extends StatefulWidget {
  /// null = naya dish, warna edit.
  final Dish? dish;

  const DishFormScreen({super.key, this.dish});

  @override
  State<DishFormScreen> createState() => _DishFormScreenState();
}

class _DishFormScreenState extends State<DishFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late final TextEditingController _price;
  late final TextEditingController _image;
  String? _category;
  bool _isVeg = true;
  bool _isPopular = false;
  bool _isAvailable = true;
  bool _saving = false;

  bool get _isNew => widget.dish == null;

  @override
  void initState() {
    super.initState();
    final d = widget.dish;
    _name = TextEditingController(text: d?.name ?? '');
    _desc = TextEditingController(text: d?.description ?? '');
    _price = TextEditingController(
      text: d == null ? '' : d.price.toStringAsFixed(0),
    );
    _image = TextEditingController(text: d?.imageUrl ?? '');
    _category = d?.category;
    _isVeg = d?.isVeg ?? true;
    _isPopular = d?.isPopular ?? false;
    _isAvailable = d?.isAvailable ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _price.dispose();
    _image.dispose();
    super.dispose();
  }

  String _makeId(String name) {
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final tail = DateTime.now().millisecondsSinceEpoch % 10000;
    return '${slug}_$tail';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_category == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Category chuno')));
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final id = widget.dish?.id ?? _makeId(_name.text.trim());
      await AdminService().saveDish(id, {
        'name': _name.text.trim(),
        'category': _category,
        'description': _desc.text.trim(),
        'price': double.parse(_price.text.trim()),
        'imageUrl': _image.text.trim(),
        'isVeg': _isVeg,
        'isPopular': _isPopular,
        'isAvailable': _isAvailable,
      }, isNew: _isNew);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(_isNew ? 'Dish add ho gayi' : 'Dish update ho gayi'),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Save nahi hua: $e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<DishProvider>().categories;

    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? 'Naya dish' : 'Dish edit karo')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            AuthField(
              controller: _name,
              label: 'Dish ka naam',
              icon: Icons.restaurant_menu_rounded,
              validator: Validators.name,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: cats.any((c) => c.name == _category)
                  ? _category
                  : null,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: [
                for (final c in cats)
                  DropdownMenuItem(
                    value: c.name,
                    child: Text('${c.emoji} ${c.name}'),
                  ),
              ],
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 12),
            AuthField(
              controller: _price,
              label: 'Price (₹)',
              icon: Icons.currency_rupee_rounded,
              keyboardType: TextInputType.number,
              validator: (v) {
                final p = double.tryParse((v ?? '').trim());
                return (p == null || p <= 0) ? 'Sahi price likho' : null;
              },
            ),
            const SizedBox(height: 12),
            AuthField(
              controller: _image,
              label: 'Image URL',
              icon: Icons.image_outlined,
              keyboardType: TextInputType.url,
              validator: (v) => !(v ?? '').trim().startsWith('http')
                  ? 'http se shuru hone wala link likho'
                  : null,
            ),
            const SizedBox(height: 12),
            AuthField(
              controller: _desc,
              label: 'Description',
              icon: Icons.notes_rounded,
              validator: (v) => (v ?? '').trim().length < 5
                  ? 'Thoda description likho'
                  : null,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Veg hai'),
              value: _isVeg,
              onChanged: (v) => setState(() => _isVeg = v),
            ),
            SwitchListTile(
              title: const Text('Popular (Home par dikhe)'),
              value: _isPopular,
              onChanged: (v) => setState(() => _isPopular = v),
            ),
            SwitchListTile(
              title: const Text('Available'),
              value: _isAvailable,
              onChanged: (v) => setState(() => _isAvailable = v),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: LoadingChild(loading: _saving, text: 'Save karo'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
