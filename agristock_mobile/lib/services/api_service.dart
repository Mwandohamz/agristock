import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/order.dart';

// The one place in the app that knows the API's URL and JSON shapes —
// exactly the same role ProductService/OrderService play in the Angular app.
//
// baseUrl is passed in at build time so the same code works against your local
// API while developing and the live Render URL once deployed:
//   flutter build apk --dart-define=API_BASE_URL=https://your-api.onrender.com/api
class ApiService {
  static const _fallbackBaseUrl = 'https://REPLACE-WITH-RENDER-API-URL.onrender.com/api';
  static const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: _fallbackBaseUrl);

  Future<List<Product>> getProducts() async {
    final response = await http.get(Uri.parse('$baseUrl/products'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load products (${response.statusCode})');
    }
    final List<dynamic> body = jsonDecode(response.body) as List<dynamic>;
    return body.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<OrderResult> placeOrder({required int customerId, required int productId, required int quantity}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'customerId': customerId,
        'items': [
          {'productId': productId, 'quantity': quantity}
        ],
      }),
    );
    if (response.statusCode != 201) {
      throw Exception(jsonDecode(response.body)?.toString() ?? 'Order failed (${response.statusCode})');
    }
    return OrderResult.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
