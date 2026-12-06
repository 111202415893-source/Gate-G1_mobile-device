import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../state/order_store.dart';
import '../widgets/responsive_content.dart';
import 'create_order_screen.dart';

class OrderListScreen extends StatelessWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderStore = context.watch<OrderStore>();
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final dateFmt = DateFormat('dd MMM yyyy HH:mm', 'id_ID');

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Pesanan')),
      body: ResponsiveContent(
        child: orderStore.orders.isEmpty
            ? const Center(child: Text('Belum ada pesanan.'))
            : ListView.builder(
                itemCount: orderStore.orders.length,
                itemBuilder: (context, index) {
                  final order = orderStore.orders[index];
                  return Card(
                    child: ExpansionTile(
                      title: Text('${order.id} · ${order.customerName}'),
                      subtitle: Text(
                          '${dateFmt.format(order.date)} · ${currency.format(order.totalAmount)}'),
                      trailing: _StatusChip(status: order.status),
                      children: [
                        ...order.items.map((item) => ListTile(
                              dense: true,
                              title: Text(item.productName),
                              subtitle: Text('${item.quantity} × ${currency.format(item.unitPrice)}'),
                              trailing: Text(currency.format(item.subtotal)),
                            )),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Wrap(
                            spacing: 8,
                            children: OrderStatus.values
                                .where((s) => s != order.status)
                                .map((s) => OutlinedButton(
                                      onPressed: () => orderStore.updateStatus(order, s),
                                      child: Text('→ ${s.label}'),
                                    ))
                                .toList(),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateOrderScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Buat Pesanan'),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final OrderStatus status;
  const _StatusChip({required this.status});

  Color get _color {
    switch (status) {
      case OrderStatus.baru:
        return Colors.blue;
      case OrderStatus.diproses:
        return Colors.orange;
      case OrderStatus.selesai:
        return Colors.green;
      case OrderStatus.dibatalkan:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(status.label, style: const TextStyle(fontSize: 12)),
      backgroundColor: _color.withOpacity(0.15),
      side: BorderSide.none,
    );
  }
}