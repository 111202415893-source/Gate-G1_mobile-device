# Changelog

## [gate-1] — Fondasi

- **Alur utama**: Buat Pesanan (pilih produk → atur kuantitas → simpan → stok berkurang → ubah status) berjalan penuh dari Dashboard sampai Daftar Pesanan.
- **Navigasi**: 4 layar (Dashboard, Katalog Produk, Buat Pesanan, Daftar Pesanan) dengan NavigationBar + Navigator.push yang konsisten.
- **Pemisahan data**: `ProductStore` dan `OrderStore` (ChangeNotifier + Provider) memegang daftar; widget hanya membaca dan memanggil aksi.
- **Tiga konfigurasi layar**: diuji di ponsel potret, ponsel landscape, dan emulator tablet; skala teks 150% tidak overflow.
- **Video demo**: [tautan unlisted YouTube]