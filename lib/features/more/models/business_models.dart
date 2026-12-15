import 'package:lelequ/features/auth/models/user_model.dart';

enum StockCategory {
  konsumsi,
  bibit,
  indukan,
}

extension StockCategoryLabel on StockCategory {
  String get label {
    switch (this) {
      case StockCategory.konsumsi:
        return 'Konsumsi';
      case StockCategory.bibit:
        return 'Bibit';
      case StockCategory.indukan:
        return 'Indukan';
    }
  }
}

enum StockDirection {
  masuk,
  keluar,
}

class StockBatch {
  final String id;
  final String pondId;
  final String pondName;
  final StockCategory category;
  final String sizeGrade;
  final int quantityEkor;
  final double weightKg;
  final DateTime updatedAt;

  const StockBatch({
    required this.id,
    required this.pondId,
    required this.pondName,
    required this.category,
    required this.sizeGrade,
    required this.quantityEkor,
    required this.weightKg,
    required this.updatedAt,
  });

  StockBatch copyWith({
    StockCategory? category,
    String? sizeGrade,
    int? quantityEkor,
    double? weightKg,
    DateTime? updatedAt,
  }) {
    return StockBatch(
      id: id,
      pondId: pondId,
      pondName: pondName,
      category: category ?? this.category,
      sizeGrade: sizeGrade ?? this.sizeGrade,
      quantityEkor: quantityEkor ?? this.quantityEkor,
      weightKg: weightKg ?? this.weightKg,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum OrderStatus {
  menunggu,
  diproses,
  siapKirim,
  selesai,
  dibatalkan,
}

extension OrderStatusLabel on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.menunggu:
        return 'Menunggu';
      case OrderStatus.diproses:
        return 'Diproses';
      case OrderStatus.siapKirim:
        return 'Siap Kirim';
      case OrderStatus.selesai:
        return 'Selesai';
      case OrderStatus.dibatalkan:
        return 'Dibatalkan';
    }
  }

  bool get isActive =>
      this == OrderStatus.menunggu ||
      this == OrderStatus.diproses ||
      this == OrderStatus.siapKirim;
}

class CustomerOrder {
  final String id;
  final String orderNumber;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final String pondId;
  final String pondName;
  final String sizeGrade;
  final double weightKg;
  final int pricePerKg;
  final int totalAmount;
  final OrderStatus status;
  final DateTime orderDate;
  final DateTime deliveryDate;
  final String paymentMethod;
  final String notes;

  const CustomerOrder({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.pondId,
    required this.pondName,
    required this.sizeGrade,
    required this.weightKg,
    required this.pricePerKg,
    required this.totalAmount,
    required this.status,
    required this.orderDate,
    required this.deliveryDate,
    required this.paymentMethod,
    required this.notes,
  });

  CustomerOrder copyWith({OrderStatus? status}) {
    return CustomerOrder(
      id: id,
      orderNumber: orderNumber,
      customerName: customerName,
      customerPhone: customerPhone,
      customerAddress: customerAddress,
      pondId: pondId,
      pondName: pondName,
      sizeGrade: sizeGrade,
      weightKg: weightKg,
      pricePerKg: pricePerKg,
      totalAmount: totalAmount,
      status: status ?? this.status,
      orderDate: orderDate,
      deliveryDate: deliveryDate,
      paymentMethod: paymentMethod,
      notes: notes,
    );
  }
}

class RevenueEntry {
  final String id;
  final DateTime date;
  final String orderNumber;
  final String customerName;
  final double weightKg;
  final int amount;
  final String paymentMethod;
  final String notes;

  const RevenueEntry({
    required this.id,
    required this.date,
    required this.orderNumber,
    required this.customerName,
    required this.weightKg,
    required this.amount,
    required this.paymentMethod,
    required this.notes,
  });
}

class MonthlyRevenueItem {
  final String monthLabel;
  final int revenue;
  final double weightKg;

  const MonthlyRevenueItem({
    required this.monthLabel,
    required this.revenue,
    required this.weightKg,
  });
}

class AppActivityEntry {
  final String id;
  final DateTime timestamp;
  final String actorName;
  final UserRole actorRole;
  final String category;
  final String title;
  final String detail;
  final String? pondId;

  const AppActivityEntry({
    required this.id,
    required this.timestamp,
    required this.actorName,
    required this.actorRole,
    required this.category,
    required this.title,
    required this.detail,
    this.pondId,
  });
}

class ManagedEmployee {
  final String id;
  final String username;
  final String fullName;
  final String jobTitle;
  final UserRole role;
  final String phone;
  final bool active;
  final List<String> assignedPondNames;

  const ManagedEmployee({
    required this.id,
    required this.username,
    required this.fullName,
    required this.jobTitle,
    required this.role,
    required this.phone,
    required this.active,
    required this.assignedPondNames,
  });

  ManagedEmployee copyWith({
    bool? active,
    List<String>? assignedPondNames,
  }) {
    return ManagedEmployee(
      id: id,
      username: username,
      fullName: fullName,
      jobTitle: jobTitle,
      role: role,
      phone: phone,
      active: active ?? this.active,
      assignedPondNames: assignedPondNames ?? this.assignedPondNames,
    );
  }
}
