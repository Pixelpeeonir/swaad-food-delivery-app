import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/address_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_data_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_theme.dart';
import '../../widgets/fade_slide.dart';
import '../auth/auth_widgets.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  void _openAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _AddAddressSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = context.watch<UserDataProvider>();
    final list = data.addresses;

    return Scaffold(
      appBar: AppBar(title: const Text('Mere addresses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('Naya address'),
      ),
      body: list.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: FadeSlide(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('📍', style: TextStyle(fontSize: 72)),
                      const SizedBox(height: 12),
                      Text(
                        'Koi address save nahi hai',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Neeche se apna pehla address jodo',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final a = list[i];
                return FadeSlide(
                  key: ValueKey(a.id),
                  delayMs: 60 * i.clamp(0, 6),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: AppTheme.softShadow(context),
                        border: a.isDefault
                            ? Border.all(color: AppColors.primary, width: 1.5)
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                a.label == 'Work'
                                    ? Icons.work_outline_rounded
                                    : Icons.home_outlined,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                a.label,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (a.isDefault)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withAlpha(30),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'Default',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.nonVeg,
                                ),
                                onPressed: () => context
                                    .read<UserDataProvider>()
                                    .deleteAddress(a.id),
                              ),
                            ],
                          ),
                          Text(
                            a.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(a.fullAddress),
                          Text(
                            'Pincode: ${a.pincode}  |  ${a.phone}',
                            style: theme.textTheme.bodySmall,
                          ),
                          if (!a.isDefault)
                            TextButton(
                              onPressed: () => context
                                  .read<UserDataProvider>()
                                  .setDefault(a.id),
                              child: const Text('Default banao'),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _AddAddressSheet extends StatefulWidget {
  const _AddAddressSheet();

  @override
  State<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<_AddAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _pincode = TextEditingController();
  String _label = 'Home';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name.text = context.read<AuthProvider>().user?.displayName ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _pincode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final data = context.read<UserDataProvider>();
    setState(() => _saving = true);
    await data.addAddress(
      AddressModel(
        id: '',
        label: _label,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        fullAddress: _address.text.trim(),
        pincode: _pincode.text.trim(),
      ),
      makeDefault: false,
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Naya address', style: theme.textTheme.titleLarge),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (final l in ['Home', 'Work', 'Other'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(l),
                        selected: _label == l,
                        onSelected: (_) => setState(() => _label = l),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              AuthField(
                controller: _name,
                label: 'Naam',
                icon: Icons.person_outline_rounded,
                validator: Validators.name,
              ),
              const SizedBox(height: 12),
              AuthField(
                controller: _phone,
                label: 'Mobile number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              const SizedBox(height: 12),
              AuthField(
                controller: _address,
                label: 'Poora address',
                icon: Icons.home_outlined,
                validator: (v) =>
                    (v ?? '').trim().length < 8 ? 'Poora address likho' : null,
              ),
              const SizedBox(height: 12),
              AuthField(
                controller: _pincode,
                label: 'Pincode',
                icon: Icons.pin_drop_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                validator: (v) =>
                    !RegExp(r'^[0-9]{6}$').hasMatch((v ?? '').trim())
                    ? '6 digit ka pincode likho'
                    : null,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: LoadingChild(loading: _saving, text: 'Save karo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
