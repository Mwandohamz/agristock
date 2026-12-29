class OrderItemResult {
  final String productName;
  final int quantity;
  final double lineTotal;

  OrderItemResult({required this.productName, required this.quantity, required this.lineTotal});

  factory OrderItemResult.fromJson(Map<String, dynamic> json) => OrderItemResult(
        productName: json['productName'] as String,
        quantity: json['quantity'] as int,
        lineTotal: (json['lineTotal'] as num).toDouble(),
      );
}

// What comes back from POST /api/orders — enough to show a confirmation screen.
class OrderResult {
  final int id;
  final String status;
  final double totalAmount;
  final List<OrderItemResult> items;

  OrderResult({required this.id, required this.status, required this.totalAmount, required this.items});

  factory OrderResult.fromJson(Map<String, dynamic> json) => OrderResult(
        id: json['id'] as int,
        status: json['status'] as String,
        totalAmount: (json['totalAmount'] as num).toDouble(),
        items: (json['items'] as List<dynamic>)
            .map((e) => OrderItemResult.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
