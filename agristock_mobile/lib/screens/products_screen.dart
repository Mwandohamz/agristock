import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/products/products_bloc.dart';
import '../blocs/products/products_event.dart';
import '../blocs/products/products_state.dart';
import '../models/product.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AgriStock — Order Stock')),
      body: BlocConsumer<ProductsBloc, ProductsState>(
        listener: (context, state) {
          if (state is ProductsLoaded && state.orderMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.orderMessage!)),
            );
          }
        },
        builder: (context, state) {
          if (state is ProductsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ProductsError) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Could not reach the API:\n${state.message}', textAlign: TextAlign.center),
            ));
          }
          final products = (state as ProductsLoaded).products;
          return RefreshIndicator(
            onRefresh: () async => context.read<ProductsBloc>().add(const LoadProducts()),
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, i) => _ProductTile(product: products[i]),
            ),
          );
        },
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final Product product;
  const _ProductTile({required this.product});

  @override
  Widget build(BuildContext context) {
    final lowStock = product.stockQuantity < 50;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        title: Text(product.name),
        subtitle: Text(
          '${product.category} · ZMW ${product.unitPrice.toStringAsFixed(2)} / ${product.unit}\n'
          'In stock: ${product.stockQuantity}',
          style: TextStyle(color: lowStock ? Colors.red[700] : null),
        ),
        isThreeLine: true,
        trailing: FilledButton(
          onPressed: product.stockQuantity > 0 ? () => _orderDialog(context, product) : null,
          child: const Text('Order'),
        ),
      ),
    );
  }

  void _orderDialog(BuildContext context, Product product) {
    int quantity = 1;
    final bloc = context.read<ProductsBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setState) => AlertDialog(
          title: Text('Order ${product.name}'),
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: quantity > 1 ? () => setState(() => quantity--) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$quantity ${product.unit}(s)', style: const TextStyle(fontSize: 16)),
              IconButton(
                onPressed: quantity < product.stockQuantity ? () => setState(() => quantity++) : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                bloc.add(PlaceOrder(productId: product.id, quantity: quantity));
              },
              child: const Text('Confirm order'),
            ),
          ],
        ),
      ),
    );
  }
}
