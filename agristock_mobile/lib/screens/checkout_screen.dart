import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/cart/cart_cubit.dart';
import '../blocs/cart/cart_state.dart';
import '../demo_customer.dart';
import '../services/api_service.dart';
import '../utils/payment_method.dart';
import 'order_confirmation_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _api = ApiService();
  String _selectedMethod = paymentOptions.first.id;
  bool _placing = false;
  String? _error;

  Future<void> _placeOrder(CartState cart) async {
    setState(() { _placing = true; _error = null; });
    try {
      final order = await _api.placeOrder(
        customerId: DemoCustomer.id,
        items: cart.items,
        paymentMethod: _selectedMethod,
      );
      if (!mounted) return;
      context.read<CartCubit>().clear();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => OrderConfirmationScreen(order: order)),
      );
    } catch (e) {
      setState(() { _error = e.toString(); _placing = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, cart) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SectionCard(
              title: 'Deliver to',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(DemoCustomer.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('${DemoCustomer.phone} · ${DemoCustomer.location}',
                      style: TextStyle(color: Colors.grey[600])),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _SectionCard(
              title: 'Order summary',
              child: Column(
                children: [
                  for (final item in cart.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(child: Text('${item.product.name} ×${item.quantity}')),
                          Text('ZMW ${item.lineTotal.toStringAsFixed(2)}'),
                        ],
                      ),
                    ),
                  const Divider(),
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                      Text('ZMW ${cart.subtotal.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _SectionCard(
              title: 'Payment method',
              child: Column(
                children: [
                  for (final option in paymentOptions)
                    RadioListTile<String>(
                      value: option.id,
                      groupValue: _selectedMethod,
                      onChanged: (v) => setState(() => _selectedMethod = v!),
                      contentPadding: EdgeInsets.zero,
                      title: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: option.color.withOpacity(0.15),
                            child: Icon(option.icon, color: option.color, size: 18),
                          ),
                          const SizedBox(width: 10),
                          Text(option.label),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Demo checkout — no real payment is processed. In production this '
                      'would call the same kind of mobile-money/card aggregator API '
                      '(e.g. PawaPay or OnTech) used for real client integrations.',
                      style: TextStyle(fontSize: 11.5, color: Colors.grey[600]),
                    ),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text('Could not place the order:\n$_error', style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _placing || cart.isEmpty ? null : () => _placeOrder(cart),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: _placing
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text('Place order · ZMW ${cart.subtotal.toStringAsFixed(2)}'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
