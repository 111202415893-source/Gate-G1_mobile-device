import 'package:flutter/foundation.dart';
import '../models/product.dart';

class ProductStore extends ChangeNotifier {
  final List<Product> _products = [
    Product(id: 'p1', name: 'Gantungan Kunci Manik Bunga', category: 'Gantungan Kunci', price: 15000, stock: 12, minStock: 5),
    Product(id: 'p2', name: 'Gelang Manik Pastel', category: 'Gelang', price: 25000, stock: 3, minStock: 5),
    Product(id: 'p3', name: 'Kalung Manik Custom', category: 'Kalung', price: 45000, stock: 8, minStock: 5),
    Product(id: 'p4', name: 'Gantungan Kunci Nama', category: 'Gantungan Kunci', price: 20000, stock: 2, minStock: 5),
    Product(id: 'p5', name: 'Gelang Manik Bintang', category: 'Gelang', price: 30000, stock: 15, minStock: 5),
  ];

  List<Product> get products => List.unmodifiable(_products);

  List<Product> get lowStockProducts =>
      _products.where((p) => p.isLowStock).toList();

  Product? findById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  bool reduceStock(String productId, int qty) {
    final product = findById(productId);
    if (product == null || qty <= 0 || product.stock < qty) return false;
    product.stock -= qty;
    notifyListeners();
    return true;
  }

  void restoreStock(String productId, int qty) {
    final product = findById(productId);
    if (product == null || qty <= 0) return;
    product.stock += qty;
    notifyListeners();
  }

  // --- FUNGSI CRUD BARU DITAMBAHKAN DI SINI (DI DALAM CLASS) ---
  void addProduct(Product product) {
    _products.add(product);
    notifyListeners();
  }

  void updateProduct(String id, Product updatedProduct) {
    final index = _products.indexWhere((p) => p.id == id);
    if (index != -1) {
      _products[index] = updatedProduct;
      notifyListeners();
    }
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}