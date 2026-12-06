class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  int stock;
  final int minStock;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    this.minStock = 5,
  });

  bool get isLowStock => stock <= minStock;
}