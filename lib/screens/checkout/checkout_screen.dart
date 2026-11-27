import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/user_data_provider.dart';
import '../../services/order_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_theme.dart';
import '../../utils/payment_config.dart';
import '../auth/auth_widgets.dart';
import '../home/main_shell.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _pincode = TextEditingController();
  String _payment = 'cod';
  bool _placing = false;
  Razorpay? _razorpay;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    final saved = context.read<UserDataProvider>().defaultAddress;
    if (saved != null) {
      _name.text = saved.name;
      _phone.text = saved.phone;
      _address.text = saved.fullAddress;
      _pincode.text = saved.pincode;
    } else {
      _name.text = user?.displayName ?? '';
    }

    if (!kIsWeb) {
      _razorpay = Razorpay();
      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
      _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
    }
  }

  @override
  void dispose() {
    _razorpay?.clear();
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _pincode.dispose();
    super.dispose();
  }

  Map<String, dynamic> _addressMap() => {
    'name': _name.text.trim(),
    'phone': _phone.text.trim(),
    'fullAddress': _address.text.trim(),
    'pincode': _pincode.text.trim(),
  };

  Future<void> _place() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    if (_payment == 'cod') {
      await _saveOrder(method: 'cod');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final razorpay = _razorpay;
    if (razorpay == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Online payment sirf Android phone par chalta hai'),
        ),
      );
      return;
    }

    final cart = context.read<CartProvider>();
    final user = context.read<AuthProvider>().user;
    setState(() => _placing = true);

    try {
      razorpay.open({
        'key': razorpayKeyId,
        'amount': (cart.total * 100).round(),
        'currency': 'INR',
        'name': 'Swaad',
        'description': '${cart.totalCount} items ka order',
        'prefill': {'contact': _phone.text.trim(), 'email': user?.email ?? ''},
        'theme': {'color': '#E4572E'},
      });
    } catch (e) {
      setState(() => _placing = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Payment shuru nahi hua: $e')),
      );
    }
  }

  void _onPaymentSuccess(PaymentSuccessResponse r) {
    _saveOrder(method: 'online', paymentId: r.paymentId);
  }

  void _onPaymentError(PaymentFailureResponse r) {
    if (!mounted) return;
    setState(() => _placing = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Payment nahi hua. Cart safe hai, dobara try karo.'),
        ),
      );
  }

  void _onExternalWallet(ExternalWalletResponse r) {}

  Future<void> _saveOrder({required String method, String? paymentId}) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final cart = context.read<CartProvider>();
    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    if (mounted) setState(() => _placing = true);
    try {
      final orderId = await OrderService().placeOrder(
        userId: user.uid,
        items: cart.items,
        subtotal: cart.subtotal,
        deliveryFee: cart.deliveryFee,
        gst: cart.gst,
        discount: cart.discount,
        total: cart.total,
        paymentMethod: method,
        paymentId: paymentId,
        couponCode: cart.coupon?.code,
        address: _addressMap(),
      );
      final total = cart.total;
      cart.clear();
      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(orderId: orderId, total: total),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Order save nahi ho paya: $e')),
      );
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Delivery address', style: theme.textTheme.titleLarge),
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
            const SizedBox(height: 24),
            Text('Payment', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            _PayTile(
              icon: Icons.payments_outlined,
              title: 'Cash on Delivery',
              subtitle: 'Khana aane par paise do',
              selected: _payment == 'cod',
              onTap: () => setState(() => _payment = 'cod'),
            ),
            const SizedBox(height: 10),
            _PayTile(
              icon: Icons.credit_card_rounded,
              title: 'Online (UPI / Card)',
              subtitle: kIsWeb
                  ? 'Sirf Android phone par chalta hai'
                  : 'Razorpay (test mode)',
              selected: _payment == 'online',
              enabled: !kIsWeb,
              onTap: () => setState(() => _payment = 'online'),
            ),
            const SizedBox(height: 24),
            // ===== HISSA 2 YAHAN SE SHURU HOGA =====
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.softShadow(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order summary',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final i in cart.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${i.quantity} x ${i.dish.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text('₹${i.total.toStringAsFixed(0)}'),
                        ],
                      ),
                    ),
                  const Divider(height: 22),
                  _line('Item total', cart.subtotal),
                  if (cart.discount > 0) _line('Discount', -cart.discount),
                  _line('Delivery', cart.deliveryFee),
                  _line('GST (5%)', cart.gst),
                  const Divider(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'To pay',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '₹${cart.total.toStringAsFixed(2)}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _placing || cart.isEmpty ? null : _place,
                child: LoadingChild(
                  loading: _placing,
                  text: _payment == 'cod'
                      ? 'Order place karo'
                      : 'Pay karo ₹${cart.total.toStringAsFixed(0)}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, double value) {
    final neg = value < 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            '${neg ? '- ' : ''}₹${value.abs().toStringAsFixed(2)}',
            style: neg ? const TextStyle(color: AppColors.veg) : null,
          ),
        ],
      ),
    );
  }
}

class _PayTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  const _PayTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    this.enabled = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: selected ? AppColors.primary.withAlpha(25) : theme.cardColor,
            border: Border.all(
              color: selected ? AppColors.primary : Colors.grey.withAlpha(80),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? AppColors.primary : Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Order hone ke baad animated success screen.
class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  final double total;

  const OrderSuccessScreen({
    super.key,
    required this.orderId,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.elasticOut,
                  builder: (context, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: const BoxDecoration(
                      color: AppColors.veg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 72,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Order place ho gaya! 🎉',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Order #${orderId.substring(0, 6).toUpperCase()}  •  ₹${total.toStringAsFixed(0)}',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Order Orders tab mein live track karo',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    MainShell.currentTab.value = 0;
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                  child: const Text('Home par jao'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
