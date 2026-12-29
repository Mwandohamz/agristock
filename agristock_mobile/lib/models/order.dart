// One product line inside a placed order — what comes back from the API,
// not what's being built locally (see CartItem for that).
class OrderLineItem {
  final int productId;
  final String productName;
  final int quantity;
  final double unitPriceAtOrderTime;
  final double lineTotal;

  OrderLineItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPriceAtOrderTime,
    required this.lineTotal,
  });

  factory OrderLineItem.fromJson(Map<String, dynamic> json) => OrderLineItem(
        productId: json['productId'] as int,
        productName: json['productName'] as String,
        quantity: json['quantity'] as int,
        unitPriceAtOrderTime: (json['unitPriceAtOrderTime'] as num).toDouble(),
        lineTotal: (json['lineTotal'] as num).toDouble(),
      );
}

// Mirrors the API's OrderDto exactly — used both for the confirmation screen
// right after checkout, and for the order-history list on the Profile tab.
class Order {
  final int id;
  final int customerId;
  final String customerName;
  final DateTime orderDate;
  final String status;
  final double totalAmount;
  final String paymentMethod;
  final List<OrderLineItem> items;

  Order({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.orderDate,
    required this.status,
    required this.totalAmount,
    required this.paymentMethod,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as int,
        customerId: json['customerId'] as int,
        customerName: json['customerName'] as String,
        orderDate: DateTime.parse(json['orderDate'] as String),
        status: json['status'] as String,
        totalAmount: (json['totalAmount'] as num).toDouble(),
        paymentMethod: (json['paymentMethod'] as String?) ?? 'Cash on Delivery',
        items: (json['items'] as List<dynamic>)
            .map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
