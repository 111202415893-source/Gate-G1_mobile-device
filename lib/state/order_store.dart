import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import 'product_store.dart';

class OrderStore extends ChangeNotifier {
  final ProductStore productStore;
  final List<Order> _orders = [];
  int _counter = 0;

  OrderStore(this.productStore);

  List<Order> get orders => List.unmodifiable(_orders);

  int countByStatus(OrderStatus status) =>
      _orders.where((o) => o.status == status).length;

  /// Membuat pesanan. Mengembalikan pesan error atau null jika sukses.
  String? createOrder({
    required String customerName,
    required Map<String, int> quantities, // productId -> qty
  }) {
    if (quantities.isEmpty) {
      return 'Pilih minimal satu produk.';
    }

    final items = <OrderItem>[];
    for (final entry in quantities.entries) {
      final product = productStore.findById(entry.key);
      if (product == null) return 'Produk tidak ditemukan.';
      final qty = entry.value;
      if (qty <= 0) {
        return 'Kuantitas ${product.name} harus lebih dari 0.';
      }
      if (qty > product.stock) {
        return 'Stok ${product.name} tidak cukup (tersisa ${product.stock}).';
      }
      items.add(OrderItem(
        productId: product.id,
        productName: product.name,
        unitPrice: product.price,
        quantity: qty,
      ));
    }

    // Kurangi stok setelah validasi lolos.
    for (final item in items) {
      productStore.reduceStock(item.productId, item.quantity);
    }

    _counter++;
    _orders.insert(
      0,
      Order(
        id: 'ORD-${_counter.toString().padLeft(3, '0')}',
        customerName: customerName.trim().isEmpty ? 'Tanpa nama' : customerName.trim(),
        date: DateTime.now(),
        items: items,
        status: OrderStatus.baru,
      ),
    );
    notifyListeners();
    return null;
  }

  void updateStatus(Order order, OrderStatus newStatus) {
    if (order.status == newStatus) return;

    // Jika batal, kembalikan stok. Jika dari batal ke status lain, kurangi lagi.
    if (newStatus == OrderStatus.dibatalkan && order.status != OrderStatus.dibatalkan) {
      for (final item in order.items) {
        productStore.restoreStock(item.productId, item.quantity);
      }
    } else if (order.status == OrderStatus.dibatalkan && newStatus != OrderStatus.dibatalkan) {
      // Validasi stok masih cukup sebelum mengaktifkan kembali.
      for (final item in order.items) {
        final p = productStore.findById(item.productId);
        if (p == null || p.stock < item.quantity) {
          // Jika tidak cukup, tolak perubahan (diam-diam kembali ke batal).
          return;
        }
      }
      for (final item in order.items) {
        productStore.reduceStock(item.productId, item.quantity);
      }
    }

    order.status = newStatus;
    notifyListeners();
  }
}