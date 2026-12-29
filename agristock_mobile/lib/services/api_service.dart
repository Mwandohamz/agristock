import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/order.dart';
import '../models/cart_item.dart';

// The one place in the app that knows the API's URL and JSON shapes —
// exactly the same role ProductService/OrderService play in the Angular app.
//
// baseUrl is passed in at build time so the same code works against your local
// API while developing and the live Render URL once deployed:
//   flutter build apk --dart-define=API_BASE_URL=https://your-api.onrender.com/api
class ApiService {
  static const _fallbackBaseUrl = 'https://agristock-6h7e.onrender.com/api';
  static const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: _fallbackBaseUrl);

  Future<List<Product>> getProducts() async {
    final response = await http.get(Uri.parse('$baseUrl/products'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load products (${response.statusCode})');
    }
    final List<dynamic> body = jsonDecode(response.body) as List<dynamic>;
    return body.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  // Places a real order for the whole cart in one call — the API already
  // supports multiple line items per order, so checkout is one request
  // however many products are in the cart.
  Future<Order> placeOrder({
    required int customerId,
    required List<CartItem> items,
    required String paymentMethod,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'customerId': customerId,
        'paymentMethod': paymentMethod,
        'items': items
            .map((i) => {'productId': i.product.id, 'quantity': i.quantity})
            .toList(),
      }),
    );
    if (response.statusCode != 201) {
      throw Exception('Order failed (${response.statusCode}): ${response.body}');
    }
    return Order.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  // Used by the Profile tab's order-history list. The API has no per-customer
  // filter endpoint, so this fetches everything and filters client-side —
  // perfectly fine at demo scale.
  Future<List<Order>> getOrdersForCustomer(int customerId) async {
    final response = await http.get(Uri.parse('$baseUrl/orders'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load orders (${response.statusCode})');
    }
    final List<dynamic> body = jsonDecode(response.body) as List<dynamic>;
    return body
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .where((o) => o.customerId == customerId)
        .toList();
  }
}
