import 'package:flutter/material.dart';
import '../demo_customer.dart';
import '../models/order.dart';
import '../services/api_service.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final _api = ApiService();
  late Future<List<Order>> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.getOrdersForCustomer(DemoCustomer.id);
  }

  Future<void> _refresh() async {
    setState(() => _future = _api.getOrdersForCustomer(DemoCustomer.id));
    await _future;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending': return Colors.amber[800]!;
      case 'Confirmed': return Colors.blue[800]!;
      case 'OutForDelivery': return Colors.deepOrange[700]!;
      case 'Delivered': return Colors.green[800]!;
      case 'Cancelled': return Colors.red[800]!;
      default: return Colors.grey[700]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your orders')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Order>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ListView(children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Could not load orders:\n${snapshot.error}', textAlign: TextAlign.center),
                ),
              ]);
            }
            final orders = snapshot.data ?? [];
            if (orders.isEmpty) {
              return ListView(children: const [
                Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No orders yet — place one from the catalogue.', textAlign: TextAlign.center),
                ),
              ]);
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, i) {
                final order = orders[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ExpansionTile(
                    title: Text('Order #${order.id} · ZMW ${order.totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${order.orderDate.toLocal().toString().split(".").first} · ${order.paymentMethod}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    trailing: Chip(
                      label: Text(order.status, style: const TextStyle(fontSize: 11, color: Colors.white)),
                      backgroundColor: _statusColor(order.status),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    children: [
                      for (final item in order.items)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Row(
                            children: [
                              Expanded(child: Text('${item.productName} ×${item.quantity}')),
                              Text('ZMW ${item.lineTotal.toStringAsFixed(2)}'),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
