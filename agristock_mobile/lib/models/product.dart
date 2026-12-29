// Mirrors the API's ProductDto exactly (same fields, same names) — the same
// contract the Angular admin's Product interface uses, just on the Dart side.
class Product {
  final int id;
  final String name;
  final String sku;
  final String category;
  final double unitPrice;
  final int stockQuantity;
  final String unit;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.unitPrice,
    required this.stockQuantity,
    required this.unit,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as int,
        name: json['name'] as String,
        sku: json['sku'] as String,
        category: json['category'] as String,
        unitPrice: (json['unitPrice'] as num).toDouble(),
        stockQuantity: json['stockQuantity'] as int,
        unit: json['unit'] as String,
      );
}
