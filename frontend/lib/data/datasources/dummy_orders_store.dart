import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lelequ/services/business_api_service.dart';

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
      'schedule': 'Hari ini, 17 Des â€¢ Sedang disiapkan',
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
      'schedule': 'Hari ini, 17 Des â€¢ Ambil di kolam',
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
      'productDetail': 'Beku Vakum Â· Ukuran Sedang (8-9 ekor / kg)',
      'paymentMethod': 'Cash / Tunai',
      'paymentBadge': 'Belum Lunas',
      'paymentStatus': 'Bayar Tunai di Kolam',
      'schedule': 'Hari ini, 17 Des â€¢ Menunggu diambil',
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
      'schedule': '16 Des 2026 â€¢ Selesai dibayar',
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
  int _monthlyRevenue = 0;
  int _completedOrdersThisMonth = 0;
  int _unreadNotificationCount = 0;
  bool _isSyncing = false;
  String? _lastSyncError;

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
  int get monthlyRevenue => _monthlyRevenue;
  int get completedOrdersThisMonth => _completedOrdersThisMonth;
  String get formattedMonthlyRevenue => _formatRupiah(_monthlyRevenue);
  List<Map<String, dynamic>> get stockActivities => _stockActivities;
  bool get isSyncing => _isSyncing;
  String? get lastSyncError => _lastSyncError;

  int get newOrdersCount {
    final localNew = _orders.where((order) => order['isNew'] == true).length;
    return localNew > _unreadNotificationCount
        ? localNew
        : _unreadNotificationCount;
  }

  int get nextSequenceNumber => 1201 + _orders.length;

  static String _formatRupiah(int amount) {
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp$buffer';
  }

  static String _formatDateLabel(String? iso) {
    if (iso == null || iso.isEmpty) return '-';
    final parsed = DateTime.tryParse(iso)?.toLocal();
    if (parsed == null) return iso;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hh = parsed.hour.toString().padLeft(2, '0');
    final mm = parsed.minute.toString().padLeft(2, '0');
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}, $hh:$mm WIB';
  }

  static String _productTypeLabel(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'LELE_BEKU':
        return 'Lele Beku';
      case 'NUGGET_LELE':
        return 'Nugget Lele';
      case 'ROLADE_LELE':
        return 'Rolade Lele';
      default:
        return 'Lele Segar';
    }
  }

  static String _toApiProductType(String? label) {
    final lower = (label ?? '').toLowerCase();
    if (lower.contains('beku')) return 'LELE_BEKU';
    if (lower.contains('nugget')) return 'NUGGET_LELE';
    if (lower.contains('rolade')) return 'ROLADE_LELE';
    return 'LELE_SEGAR';
  }

  static String _paymentMethodLabel(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'CASH':
        return 'Cash / Tunai';
      case 'TRANSFER_BANK':
        return 'Transfer Bank';
      case 'QRIS':
        return 'QRIS';
      default:
        return 'COD (Bayar di Tempat)';
    }
  }

  static String _toApiPaymentMethod(String? label) {
    final lower = (label ?? '').toLowerCase();
    if (lower.contains('transfer')) return 'TRANSFER_BANK';
    if (lower.contains('qris')) return 'QRIS';
    if (lower.contains('cash') || lower.contains('tunai')) return 'CASH';
    return 'COD';
  }

  static String _paymentBadgeLabel(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'LUNAS':
        return 'Lunas';
      case 'UANG_DP':
        return 'Uang DP';
      case 'DIBATALKAN':
        return 'Dibatalkan';
      default:
        return 'Belum Lunas';
    }
  }

  static String _toApiPaymentStatus(String? label) {
    switch ((label ?? '').toLowerCase()) {
      case 'lunas':
        return 'LUNAS';
      case 'uang dp':
        return 'UANG_DP';
      case 'dibatalkan':
        return 'DIBATALKAN';
      default:
        return 'BELUM_LUNAS';
    }
  }

  static String _orderStatusLabel(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'MENUNGGU':
        return 'Menunggu';
      case 'SELESAI':
        return 'Selesai';
      case 'DIBATALKAN':
        return 'Dibatalkan';
      default:
        return 'Diproses';
    }
  }

  static String _toApiOrderStatus(String? label) {
    switch ((label ?? '').toLowerCase()) {
      case 'menunggu':
        return 'MENUNGGU';
      case 'selesai':
        return 'SELESAI';
      case 'dibatalkan':
        return 'DIBATALKAN';
      default:
        return 'DIPROSES';
    }
  }

  Map<String, dynamic> _mapOrderFromApi(Map<String, dynamic> json) {
    final weightNum = (json['weightKg'] as num?)?.toDouble() ?? 0;
    final weightStr = weightNum % 1 == 0
        ? '${weightNum.toInt()} kg'
        : '${weightNum.toStringAsFixed(1)} kg';
    final pricePerKg = (json['pricePerKg'] as num?)?.toInt() ?? 25000;
    final totalAmount = (json['totalAmount'] as num?)?.toInt() ?? 0;
    final customerType =
        (json['customerType'] ?? 'Pesanan WhatsApp').toString();
    final paymentBadge = _paymentBadgeLabel(json['paymentStatus']?.toString());

    return {
      'id': (json['id'] ?? '').toString(),
      'orderNumber': (json['orderNumber'] ?? '').toString(),
      'orderDate': _formatDateLabel(json['createdAt']?.toString()),
      'name': (json['customerName'] ?? '').toString(),
      'category': customerType,
      'customerType': customerType,
      'phone': (json['customerPhone'] ?? '').toString(),
      'weight': weightStr,
      'total': _formatRupiah(totalAmount),
      'pricePerKg': '${_formatRupiah(pricePerKg)}/kg',
      'unitPrice': _formatRupiah(pricePerKg),
      'productName': _productTypeLabel(json['productType']?.toString()),
      'productDetail': (json['productDetail'] ?? 'Grade Konsumsi').toString(),
      'paymentMethod': _paymentMethodLabel(json['paymentMethod']?.toString()),
      'paymentBadge': paymentBadge,
      'paymentStatus': paymentBadge == 'Lunas'
          ? 'Terbayar Penuh'
          : paymentBadge == 'Dibatalkan'
              ? 'Pesanan Dibatalkan'
              : 'Menunggu Pembayaran',
      'schedule': (json['scheduleNote'] ?? 'Sedang diproses').toString(),
      'status': _orderStatusLabel(json['status']?.toString()),
      'isNew': false,
      'icon': customerType.toLowerCase().contains('instansi')
          ? Icons.apartment_outlined
          : Icons.person_outline,
    };
  }

  Map<String, dynamic> _mapMutationFromApi(Map<String, dynamic> json) {
    final isIn = (json['type']?.toString().toUpperCase() ?? 'IN') == 'IN';
    final weightNum = (json['weightKg'] as num?)?.toDouble() ?? 0;
    final weightVal = weightNum % 1 == 0
        ? weightNum.toInt().toString()
        : weightNum.toStringAsFixed(1);

    return {
      'id': (json['id'] ?? '').toString(),
      'title': (json['title'] ?? '').toString(),
      'type': isIn ? 'Stok Masuk' : 'Stok Keluar',
      'date': _formatDateLabel(json['createdAt']?.toString()),
      'weight': '${isIn ? '+' : '-'}$weightVal kg',
      'isIn': isIn,
      'icon': isIn ? Icons.add : Icons.north_east,
    };
  }

  // Assisted-by: Antigravity:gemini-4-neon (2026-12-22)
  Future<void> syncFromApi({bool includeAdminReports = true}) async {
    if (_isSyncing) return;
    _isSyncing = true;
    _lastSyncError = null;
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>([
        BusinessApiService.instance.getOrders(),
        BusinessApiService.instance.getStockSummary(),
        BusinessApiService.instance.getNotifications(isRead: false),
        if (includeAdminReports)
          BusinessApiService.instance.getDashboardReport(),
      ]);

      final apiOrders = results[0] as List<Map<String, dynamic>>;
      final stockSummary = results[1] as Map<String, dynamic>;
      final notifPayload = results[2] as Map<String, dynamic>;

      _orders
        ..clear()
        ..addAll(apiOrders.map(_mapOrderFromApi));

      _currentStock = (stockSummary['currentStockKg'] as num?)?.round() ?? 0;
      _totalStockIn = (stockSummary['totalStockInKg'] as num?)?.round() ?? 0;
      if (includeAdminReports && results.length > 3) {
        final dashboardReport = results[3] as Map<String, dynamic>;
        _monthlyRevenue =
            (dashboardReport['monthlyRevenue'] as num?)?.round() ?? 0;
        _completedOrdersThisMonth =
            (dashboardReport['completedOrdersThisMonth'] as num?)?.toInt() ?? 0;
      }
      final mutations = List<Map<String, dynamic>>.from(
        stockSummary['recentMutations'] as List,
      );
      _stockActivities
        ..clear()
        ..addAll(mutations.map(_mapMutationFromApi));

      _unreadNotificationCount =
          (notifPayload['unreadCount'] as num?)?.toInt() ?? 0;
    } catch (e) {
      _lastSyncError = e.toString();
      debugPrint('DummyOrdersStore.syncFromApi error: $e');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  int _parseIntAmount(dynamic raw, int fallback) {
    final cleaned = (raw ?? '').toString().replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(cleaned) ?? fallback;
  }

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
    unawaited(
      BusinessApiService.instance
          .createStockMutation({
            'type': 'IN',
            'title': title,
            'weightKg': addedWeight,
          })
          .then((_) => syncFromApi())
          .catchError((Object e) {
            _lastSyncError = e.toString();
            debugPrint('addStock API error: $e');
          }),
    );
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
    unawaited(
      BusinessApiService.instance
          .createStockMutation({
            'type': 'OUT',
            'title': title,
            'weightKg': weight,
          })
          .then((_) => syncFromApi())
          .catchError((Object e) {
            _lastSyncError = e.toString();
            debugPrint('reduceStock API error: $e');
          }),
    );
  }

  // Assisted-by: Antigravity:gemini-4-neon (2026-12-22)
  Future<void> addOrder(Map<String, dynamic> newOrder) async {
    final weightKg = _parseWeightKg(newOrder['weight']);
    final pricePerKg = _parseIntAmount(
      newOrder['unitPrice'] ?? newOrder['pricePerKg'],
      25000,
    );
    final dpAmount = newOrder['dpAmount'] is int
        ? newOrder['dpAmount'] as int
        : _parseIntAmount(newOrder['dpAmount'], 0);

    try {
      await BusinessApiService.instance.createOrder({
        'customerName': (newOrder['name'] ?? 'Pelanggan').toString(),
        'customerPhone': (newOrder['phone'] ?? '-').toString(),
        'customerType':
            (newOrder['customerType'] ?? 'Pesanan WhatsApp').toString(),
        'productType': _toApiProductType(newOrder['productName']?.toString()),
        if (newOrder['productDetail'] != null)
          'productDetail': newOrder['productDetail'].toString(),
        'weightKg': weightKg > 0 ? weightKg : 1,
        'pricePerKg': pricePerKg > 0 ? pricePerKg : 25000,
        if (dpAmount > 0) 'dpAmount': dpAmount,
        'paymentMethod':
            _toApiPaymentMethod(newOrder['paymentMethod']?.toString()),
        'paymentStatus':
            _toApiPaymentStatus(newOrder['paymentBadge']?.toString()),
        'status': _toApiOrderStatus(newOrder['status']?.toString()),
        if (newOrder['schedule'] != null)
          'scheduleNote': newOrder['schedule'].toString(),
      });
      await syncFromApi();
    } catch (e) {
      _lastSyncError = e.toString();
      debugPrint('addOrder API error: $e');
      notifyListeners();
      rethrow;
    }
  }

  void markOrderSeen(Map<String, dynamic> order) {
    if (order['isNew'] == true) {
      order['isNew'] = false;
      notifyListeners();
    }
  }

  void markAllSeen() {
    var changed = _unreadNotificationCount > 0;
    _unreadNotificationCount = 0;
    for (final order in _orders) {
      if (order['isNew'] == true) {
        order['isNew'] = false;
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
    unawaited(
      BusinessApiService.instance.markAllNotificationsRead().catchError((Object e) {
        _lastSyncError = e.toString();
        debugPrint('markAllSeen API error: $e');
      }),
    );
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
      order['schedule'] = 'Siap â€¢ Menunggu diambil pelanggan';
      if (isCashOrCod) {
        order['paymentBadge'] = 'Belum Lunas';
        order['paymentStatus'] =
            method.contains('COD') ? 'Bayar saat Ambil' : 'Bayar Tunai di Kolam';
      }
    } else if (nextStatus == 'Selesai') {
      order['schedule'] = 'Selesai diambil â€¢ Terbayar';
      order['paymentBadge'] = 'Lunas';
      order['paymentStatus'] = 'Terbayar Penuh';
    } else if (nextStatus == 'Dibatalkan') {
      order['schedule'] = 'Stok dikembalikan';
      order['paymentBadge'] = 'Dibatalkan';
      order['paymentStatus'] = 'Pesanan Dibatalkan';
    }

    notifyListeners();

    final orderId = order['id']?.toString();
    if (orderId != null && orderId.isNotEmpty) {
      unawaited(
        BusinessApiService.instance
            .updateOrder(orderId, {
              'status': _toApiOrderStatus(nextStatus),
              if (order['schedule'] != null)
                'scheduleNote': order['schedule'].toString(),
            })
            .then((_) => syncFromApi())
            .catchError((Object e) {
              _lastSyncError = e.toString();
              debugPrint('updateStatus API error: $e');
            }),
      );
    }
  }
}
