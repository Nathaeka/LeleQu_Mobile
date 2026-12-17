import 'package:flutter/material.dart';

// Assisted-by: Antigravity:gemini-4-hydrogen (2026-12-17)
class DummyOrdersStore extends ChangeNotifier {
  DummyOrdersStore._();

  static final DummyOrdersStore instance = DummyOrdersStore._();

  final List<Map<String, dynamic>> _orders = [
    {
      'orderNumber': '#ORD-2026-1201',
      'orderDate': '17 Des 2026, 08:30 WIB',
      'name': 'Dapur MBG Desa Bojongsari',
      'category': 'Program Makan Bergizi Gratis',
      'customerType': 'Mitra Instansi',
      'phone': '+62 813-4455-7788',
      'weight': '45 kg',
      'total': 'Rp1.125.000',
      'pricePerKg': 'Rp25.000/kg',
      'unitPrice': 'Rp25.000',
      'productName': 'Lele Segar',
      'productDetail': 'Grade Konsumsi (8-10 ekor / kg)',
      'paymentMethod': 'Transfer Bank BCA',
      'paymentBadge': 'Lunas',
      'paymentStatus': 'Terbayar Penuh',
      'schedule': 'Hari ini, 17 Des • Sedang disiapkan',
      'status': 'Diproses',
      'isNew': false,
      'icon': Icons.apartment_outlined,
    },
    {
      'orderNumber': '#ORD-2026-1202',
      'orderDate': '17 Des 2026, 09:15 WIB',
      'name': 'Budi Santoso',
      'category': 'Pelanggan Tetap',
      'customerType': 'Pelanggan Tetap',
      'phone': '+62 812-9876-5432',
      'weight': '20 kg',
      'total': 'Rp500.000',
      'pricePerKg': 'Rp25.000/kg',
      'unitPrice': 'Rp25.000',
      'productName': 'Lele Segar',
      'productDetail': 'Grade Konsumsi (8-10 ekor / kg)',
      'paymentMethod': 'COD (Bayar di Tempat)',
      'paymentBadge': 'Belum Lunas',
      'paymentStatus': 'Bayar saat Ambil',
      'schedule': 'Hari ini, 17 Des • Ambil di kolam',
      'status': 'Diproses',
      'isNew': false,
      'icon': Icons.person_outline,
    },
    {
      'orderNumber': '#ORD-2026-1203',
      'orderDate': '17 Des 2026, 10:00 WIB',
      'name': 'Rina Wijaya',
      'category': 'Pelanggan Baru',
      'customerType': 'Pelanggan Baru',
      'phone': '+62 857-2233-4411',
      'weight': '12 kg',
      'total': 'Rp300.000',
      'pricePerKg': 'Rp25.000/kg',
      'unitPrice': 'Rp25.000',
      'productName': 'Lele Beku (Sedang)',
      'productDetail': 'Beku Vakum · Ukuran Sedang (8-9 ekor / kg)',
      'paymentMethod': 'Cash / Tunai',
      'paymentBadge': 'Belum Lunas',
      'paymentStatus': 'Bayar Tunai di Kolam',
      'schedule': 'Hari ini, 17 Des • Menunggu diambil',
      'status': 'Menunggu',
      'isNew': false,
      'icon': Icons.shopping_bag_outlined,
    },
    {
      'orderNumber': '#ORD-2026-1204',
      'orderDate': '16 Des 2026, 14:20 WIB',
      'name': 'Rahman Hakim',
      'category': 'Pelanggan Tetap',
      'customerType': 'Pelanggan Tetap',
      'phone': '+62 819-6677-8899',
      'weight': '30 kg',
      'total': 'Rp750.000',
      'pricePerKg': 'Rp25.000/kg',
      'unitPrice': 'Rp25.000',
      'productName': 'Nugget Lele',
      'productDetail': 'Olahan Siap Goreng (Kemasan 500g)',
      'paymentMethod': 'Cash / Tunai',
      'paymentBadge': 'Lunas',
      'paymentStatus': 'Terbayar Penuh',
      'schedule': '16 Des 2026 • Selesai dibayar',
      'status': 'Selesai',
      'isNew': false,
      'icon': Icons.person_outline,
    },
    {
      'orderNumber': '#ORD-2026-1205',
      'orderDate': '15 Des 2026, 11:05 WIB',
      'name': 'Dewi Lestari',
      'category': 'Pelanggan Reguler',
      'customerType': 'Pelanggan Reguler',
      'phone': '+62 821-3344-5566',
      'weight': '10 kg',
      'total': 'Rp250.000',
      'pricePerKg': 'Rp25.000/kg',
      'unitPrice': 'Rp25.000',
      'productName': 'Rolade Lele',
      'productDetail': 'Olahan Siap Saji (Kemasan Roll)',
      'paymentMethod': 'COD (Bayar di Tempat)',
      'paymentBadge': 'Dibatalkan',
      'paymentStatus': 'Pesanan Dibatalkan',
      'schedule': 'Stok dikembalikan',
      'status': 'Dibatalkan',
      'isNew': false,
      'icon': Icons.person_outline,
    },
  ];

  int _currentStock = 125;
  int _totalStockIn = 200;

  final List<Map<String, dynamic>> _stockActivities = [
    {
      'title': 'Hasil Panen Kolam A1',
      'type': 'Stok Masuk',
      'date': '17 Des 2026, 07:30',
      'weight': '+50 kg',
      'isIn': true,
      'icon': Icons.add,
    },
    {
      'title': 'Pesanan Dapur MBG Desa Bojongsari',
      'type': 'Stok Keluar',
      'date': '17 Des 2026, 08:30',
      'weight': '-45 kg',
      'isIn': false,
      'icon': Icons.north_east,
    },
    {
      'title': 'Pesanan Budi Santoso',
      'type': 'Stok Keluar',
      'date': '17 Des 2026, 09:15',
      'weight': '-20 kg',
      'isIn': false,
      'icon': Icons.shopping_cart_outlined,
    },
    {
      'title': 'Panen Kolam B1',
      'type': 'Stok Masuk',
      'date': '16 Des 2026, 07:00',
      'weight': '+150 kg',
      'isIn': true,
      'icon': Icons.inventory_2_outlined,
    },
    {
      'title': 'Pesanan Rahman Hakim',
      'type': 'Stok Keluar',
      'date': '16 Des 2026, 14:20',
      'weight': '-30 kg',
      'isIn': false,
      'icon': Icons.north_east,
    },
  ];

  List<Map<String, dynamic>> get orders => _orders;
  int get currentStock => _currentStock;
  int get totalStockIn => _totalStockIn;
  List<Map<String, dynamic>> get stockActivities => _stockActivities;

  int get newOrdersCount =>
      _orders.where((order) => order['isNew'] == true).length;

  int get nextSequenceNumber => 1201 + _orders.length;

  int _parseWeightKg(dynamic rawWeight) {
    final cleaned = rawWeight
        .toString()
        .replaceAll(RegExp(r'[^0-9.,]'), '')
        .replaceAll(',', '.');
    final parsed = double.tryParse(cleaned) ?? 0;
    return parsed.round();
  }

  void addStock(int addedWeight, String title) {
    if (addedWeight <= 0) return;
    _currentStock += addedWeight;
    _totalStockIn += addedWeight;
    _stockActivities.insert(0, {
      'title': title,
      'type': 'Stok Masuk',
      'date': 'Baru saja',
      'weight': '+$addedWeight kg',
      'isIn': true,
      'icon': Icons.add,
    });
    notifyListeners();
  }

  void reduceStock(int weight, String title) {
    if (weight <= 0) return;
    _currentStock = (_currentStock - weight).clamp(0, 99999);
    _stockActivities.insert(0, {
      'title': title,
      'type': 'Stok Keluar',
      'date': 'Baru saja',
      'weight': '-$weight kg',
      'isIn': false,
      'icon': Icons.north_east,
    });
    notifyListeners();
  }

  void addOrder(Map<String, dynamic> newOrder) {
    newOrder['isNew'] = true;
    _orders.insert(0, newOrder);
    notifyListeners();
  }

  void markOrderSeen(Map<String, dynamic> order) {
    if (order['isNew'] == true) {
      order['isNew'] = false;
      notifyListeners();
    }
  }

  void markAllSeen() {
    var changed = false;
    for (final order in _orders) {
      if (order['isNew'] == true) {
        order['isNew'] = false;
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  void updateStatus(Map<String, dynamic> order, String nextStatus) {
    final previousStatus = order['status'] as String?;
    order['status'] = nextStatus;
    order['isNew'] = false;

    final weightKg = _parseWeightKg(order['weight']);
    if (previousStatus != 'Selesai' && nextStatus == 'Selesai' && weightKg > 0) {
      _currentStock = (_currentStock - weightKg).clamp(0, 99999);
      _stockActivities.insert(0, {
        'title': 'Pesanan ${order['name']}',
        'type': 'Stok Keluar',
        'date': 'Baru saja',
        'weight': '-$weightKg kg',
        'isIn': false,
        'icon': Icons.north_east,
      });
    } else if (previousStatus == 'Selesai' &&
        nextStatus != 'Selesai' &&
        weightKg > 0) {
      _currentStock += weightKg;
      _stockActivities.insert(0, {
        'title': 'Pengembalian (${order['name']})',
        'type': 'Stok Masuk',
        'date': 'Baru saja',
        'weight': '+$weightKg kg',
        'isIn': true,
        'icon': Icons.undo_rounded,
      });
    }
    final method = (order['paymentMethod'] ?? '').toString();
    final isCashOrCod = method.contains('COD') || method.contains('Cash');

    if (nextStatus == 'Diproses') {
      order['schedule'] = 'Sedang disiapkan di kolam';
      if (isCashOrCod) {
        order['paymentBadge'] = 'Belum Lunas';
        order['paymentStatus'] =
            method.contains('COD') ? 'Bayar saat Ambil' : 'Bayar Tunai di Kolam';
      } else {
        order['paymentBadge'] = 'Lunas';
        order['paymentStatus'] = 'Terbayar Penuh';
      }
    } else if (nextStatus == 'Menunggu') {
      order['schedule'] = 'Siap • Menunggu diambil pelanggan';
      if (isCashOrCod) {
        order['paymentBadge'] = 'Belum Lunas';
        order['paymentStatus'] =
            method.contains('COD') ? 'Bayar saat Ambil' : 'Bayar Tunai di Kolam';
      }
    } else if (nextStatus == 'Selesai') {
      order['schedule'] = 'Selesai diambil • Terbayar';
      order['paymentBadge'] = 'Lunas';
      order['paymentStatus'] = 'Terbayar Penuh';
    } else if (nextStatus == 'Dibatalkan') {
      order['schedule'] = 'Stok dikembalikan';
      order['paymentBadge'] = 'Dibatalkan';
      order['paymentStatus'] = 'Pesanan Dibatalkan';
    }

    notifyListeners();
  }
}
