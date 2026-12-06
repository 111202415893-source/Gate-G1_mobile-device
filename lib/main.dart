import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart'; // <-- Tambahkan ini

import 'state/product_store.dart';
import 'state/order_store.dart';
import 'screens/home_shell.dart';

// Ubah menjadi async
void main() async {
  // Tambahkan 2 baris ini
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  runApp(const BeadBizApp());
}

class BeadBizApp extends StatelessWidget {
  const BeadBizApp({super.key});

  @override
  Widget build(BuildContext context) {
    final productStore = ProductStore();
    final orderStore = OrderStore(productStore);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: productStore),
        ChangeNotifierProvider.value(value: orderStore),
      ],
      child: MaterialApp(
        title: 'BeadBiz',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF1565C0),
        ),
        home: const HomeShell(),
      ),
    );
  }
}