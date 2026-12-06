import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../state/product_store.dart';
import '../widgets/responsive_content.dart';
import 'product_form_screen.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProductStore>();
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Produk')),
      body: ResponsiveContent(
        child: store.products.isEmpty 
            ? const Center(child: Text('Belum ada produk.'))
            : ListView.separated(
                itemCount: store.products.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final p = store.products[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: p.isLowStock ? Colors.orange.shade100 : Colors.blue.shade100,
                      child: Icon(
                        p.isLowStock ? Icons.warning_amber_rounded : Icons.spa,
                        color: p.isLowStock ? Colors.orange : Colors.blue,
                      ),
                    ),
                    title: Text(p.name),
                    subtitle: Text('${p.category} · ${currency.format(p.price)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Stok: ${p.stock}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: p.isLowStock ? Colors.orange : null,
                                )),
                            if (p.isLowStock)
                              const Text('Stok rendah',
                                  style: TextStyle(fontSize: 11, color: Colors.orange)),
                          ],
                        ),
                        const SizedBox(width: 8),
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductFormScreen(existingProduct: p),
                                ),
                              );
                            } else if (value == 'delete') {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Hapus Produk?'),
                                  content: Text('Yakin ingin menghapus ${p.name}?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
                                    FilledButton(
                                      onPressed: () {
                                        store.deleteProduct(p.id);
                                        Navigator.pop(ctx);
                                      },
                                      child: const Text('Hapus'),
                                    ),
                                  ],
                                ),
                              );
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'edit', child: Text('Edit')),
                            const PopupMenuItem(value: 'delete', child: Text('Hapus', style: TextStyle(color: Colors.red))),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProductFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
    );
  }
}