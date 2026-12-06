import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../state/product_store.dart';
import '../state/order_store.dart';
import '../widgets/responsive_content.dart';
import 'create_order_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productStore = context.watch<ProductStore>();
    final orderStore = context.watch<OrderStore>();

    return Scaffold(
      appBar: AppBar(title: const Text('BeadBiz')),
      body: ResponsiveContent(
        child: ListView(
          children: [
            _SummaryCard(
              icon: Icons.inventory_2,
              title: 'Produk Aktif',
              value: '${productStore.products.length}',
              color: Colors.blue,
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              icon: Icons.warning_amber_rounded,
              title: 'Stok Rendah',
              value: '${productStore.lowStockProducts.length}',
              color: Colors.orange,
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pesanan per Status',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...OrderStatus.values.map((s) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(s.label),
                              Chip(label: Text('${orderStore.countByStatus(s)}')),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ),
            if (productStore.lowStockProducts.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                color: Colors.orange.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Perlu Restock',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...productStore.lowStockProducts.map((p) => ListTile(
                            dense: true,
                            leading: const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                            title: Text(p.name),
                            trailing: Text('Sisa ${p.stock}'),
                          )),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CreateOrderScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Buat Pesanan'),
            ),
            const SizedBox(height: 8),
            Text(
              'Total pesanan tercatat: ${orderStore.orders.length}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}