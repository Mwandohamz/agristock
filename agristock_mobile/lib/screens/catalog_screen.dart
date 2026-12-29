import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/products/products_bloc.dart';
import '../blocs/products/products_event.dart';
import '../blocs/products/products_state.dart';
import '../blocs/cart/cart_cubit.dart';
import '../blocs/cart/cart_state.dart';
import '../models/product.dart';
import '../utils/product_icon.dart';

class CatalogScreen extends StatelessWidget {
  final VoidCallback onOpenCart;
  const CatalogScreen({super.key, required this.onOpenCart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AgriStock'),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, cart) => IconButton(
              onPressed: onOpenCart,
              icon: Badge(
                label: Text('${cart.itemCount}'),
                isLabelVisible: cart.itemCount > 0,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<ProductsBloc, ProductsState>(
        builder: (context, state) {
          if (state is ProductsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is ProductsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not reach the API:\n${state.message}', textAlign: TextAlign.center),
              ),
            );
          }
          final products = (state as ProductsLoaded).products;
          return RefreshIndicator(
            onRefresh: () async => context.read<ProductsBloc>().add(const LoadProducts()),
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: products.length,
              itemBuilder: (context, i) => _ProductCard(product: products[i]),
            ),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatefulWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final lowStock = product.stockQuantity < 50;
    final outOfStock = product.stockQuantity == 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: Colors.green[50],
            padding: const EdgeInsets.all(14),
            child: Image.asset(productIconAsset(product.name, product.unit), height: 72),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.category.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
                Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('ZMW ${product.unitPrice.toStringAsFixed(2)} / ${product.unit}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  outOfStock ? 'Out of stock' : '${product.stockQuantity} in stock',
                  style: TextStyle(fontSize: 12, color: outOfStock || lowStock ? Colors.red[700] : Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                if (!outOfStock)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _QuantityStepper(
                        quantity: _quantity,
                        onChanged: (q) => setState(() => _quantity = q.clamp(1, product.stockQuantity)),
                      ),
                      IconButton.filled(
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          context.read<CartCubit>().add(product, quantity: _quantity);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Added ${product.name} ×$_quantity to cart'), duration: const Duration(seconds: 1)),
                          );
                          setState(() => _quantity = 1);
                        },
                        icon: const Icon(Icons.add_shopping_cart, size: 18),
                      ),
                    ],
                  )
                else
                  const Text('Unavailable', style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onChanged;
  const _QuantityStepper({required this.quantity, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _stepButton(Icons.remove, () => onChanged(quantity - 1)),
        SizedBox(width: 22, child: Text('$quantity', textAlign: TextAlign.center)),
        _stepButton(Icons.add, () => onChanged(quantity + 1)),
      ],
    );
  }

  Widget _stepButton(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(padding: const EdgeInsets.all(2), child: Icon(icon, size: 16)),
      );
}
