import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../state/product_store.dart';
import '../state/order_store.dart';
import '../widgets/responsive_content.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final Map<String, int> _quantities = {};
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _setQty(Product p, int qty) {
    setState(() {
      if (qty <= 0) {
        _quantities.remove(p.id);
      } else {
        _quantities[p.id] = qty > p.stock ? p.stock : qty;
      }
    });
  }

  double _total(ProductStore store) {
    double total = 0;
    _quantities.forEach((id, qty) {
      final p = store.findById(id);
      if (p != null) total += p.price * qty;
    });
    return total;
  }

  void _simpan() {
    final orderStore = context.read<OrderStore>();
    final error = orderStore.createOrder(
      customerName: _nameController.text,
      quantities: _quantities,
    );
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pesanan berhasil dibuat.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProductStore>();
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final total = _total(store);

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Pesanan')),
      body: ResponsiveContent(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pelanggan (opsional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Pilih Produk',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...store.products.map((p) {
                    final qty = _quantities[p.id] ?? 0;
                    return Card(
                      child: ListTile(
                        title: Text(p.name),
                        subtitle: Text('${currency.format(p.price)} · stok ${p.stock}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: qty > 0 ? () => _setQty(p, qty - 1) : null,
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            SizedBox(
                              width: 28,
                              child: Text('$qty', textAlign: TextAlign.center),
                            ),
                            IconButton(
                              onPressed: qty < p.stock ? () => _setQty(p, qty + 1) : null,
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total: ${currency.format(total)}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _quantities.isEmpty ? null : _simpan,
                      icon: const Icon(Icons.save),
                      label: const Text('Simpan'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}