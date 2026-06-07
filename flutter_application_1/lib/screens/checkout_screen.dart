import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  int _step = 0;
  bool _loading = false;
  int _paymentMethod = 0;

  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cardCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _phoneCtrl.dispose();
    _cardCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    context.read<CartProvider>().clearCart();
    setState(() {
      _loading = false;
      _step = 2; // success
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Checkout',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _step == 2 ? _buildSuccess(context) : _buildCheckoutForm(cart, theme),
    );
  }

  Widget _buildSuccess(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.green[50],
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_outline,
                  color: Colors.green, size: 60),
            ),
            const SizedBox(height: 24),
            const Text(
              'Order Placed! 🎉',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 26),
            ),
            const SizedBox(height: 12),
            Text(
              'Your order has been placed successfully.\nYou will receive a confirmation shortly.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text('Continue Shopping',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckoutForm(CartProvider cart, ThemeData theme) {
    return Column(
      children: [
        // Steps indicator
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              _stepDot(0, 'Shipping'),
              Expanded(
                child: Container(height: 2, color: _step >= 1 ? theme.colorScheme.primary : Colors.grey[300]),
              ),
              _stepDot(1, 'Payment'),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Form(
              key: _formKey,
              child: _step == 0 ? _shippingForm() : _paymentForm(theme),
            ),
          ),
        ),
        // Bottom bar
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 16,
                  offset: const Offset(0, -4))
            ],
          ),
          child: Column(
            children: [
              if (_step == 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(
                        '\$${cart.totalAmount.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _loading
                      ? null
                      : () {
                          if (!_formKey.currentState!.validate()) return;
                          if (_step == 0) {
                            setState(() => _step = 1);
                          } else {
                            _placeOrder();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          _step == 0 ? 'Continue to Payment' : 'Place Order',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _shippingForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Shipping Address',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 16),
        _field(_nameCtrl, 'Full Name', Icons.person_outline),
        const SizedBox(height: 14),
        _field(_phoneCtrl, 'Phone Number', Icons.phone_outlined,
            keyboard: TextInputType.phone),
        const SizedBox(height: 14),
        _field(_addressCtrl, 'Street Address', Icons.home_outlined),
        const SizedBox(height: 14),
        _field(_cityCtrl, 'City / Province', Icons.location_city_outlined),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _paymentForm(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Method',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 16),
        ...List.generate(3, (i) {
          final labels = ['Credit / Debit Card', 'ABA Pay', 'Cash on Delivery'];
          final icons = [Icons.credit_card, Icons.qr_code, Icons.money];
          return GestureDetector(
            onTap: () => setState(() => _paymentMethod = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _paymentMethod == i
                    ? theme.colorScheme.primary.withOpacity(0.07)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _paymentMethod == i
                      ? theme.colorScheme.primary
                      : Colors.grey[200]!,
                  width: _paymentMethod == i ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(icons[i],
                      color: _paymentMethod == i
                          ? theme.colorScheme.primary
                          : Colors.grey),
                  const SizedBox(width: 12),
                  Text(labels[i],
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _paymentMethod == i
                              ? theme.colorScheme.primary
                              : Colors.black)),
                  const Spacer(),
                  if (_paymentMethod == i)
                    Icon(Icons.check_circle,
                        color: theme.colorScheme.primary, size: 20),
                ],
              ),
            ),
          );
        }),
        if (_paymentMethod == 0) ...[
          const SizedBox(height: 16),
          const Text('Card Details',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 12),
          _field(_cardCtrl, 'Card Number', Icons.credit_card,
              keyboard: TextInputType.number),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: _field(_expiryCtrl, 'MM/YY', Icons.calendar_today)),
              const SizedBox(width: 12),
              Expanded(child: _field(_cvvCtrl, 'CVV', Icons.lock_outline)),
            ],
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon,
      {TextInputType? keyboard}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboard,
      validator: (v) => v!.isEmpty ? 'Required' : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey[400]),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
        ),
      ),
    );
  }

  Widget _stepDot(int index, String label) {
    final theme = Theme.of(context);
    final active = _step >= index;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: active ? theme.colorScheme.primary : Colors.grey[300],
            shape: BoxShape.circle,
          ),
          child: Center(
            child: active && _step > index
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : Text('${index + 1}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: active ? theme.colorScheme.primary : Colors.grey,
                fontWeight:
                    active ? FontWeight.w600 : FontWeight.normal)),
      ],
    );
  }
}
