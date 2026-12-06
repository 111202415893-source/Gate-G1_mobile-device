import 'order_item.dart';

enum OrderStatus { baru, diproses, selesai, dibatalkan }

extension OrderStatusLabel on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.baru:
        return 'Baru';
      case OrderStatus.diproses:
        return 'Diproses';
      case OrderStatus.selesai:
        return 'Selesai';
      case OrderStatus.dibatalkan:
        return 'Dibatalkan';
    }
  }
}

class Order {
  final String id;
  final String customerName;
  final DateTime date;
  final List<OrderItem> items;
  OrderStatus status;

  Order({
    required this.id,
    required this.customerName,
    required this.date,
    required this.items,
    this.status = OrderStatus.baru,
  });

  double get totalAmount =>
      items.fold(0.0, (sum, item) => sum + item.subtotal);
}