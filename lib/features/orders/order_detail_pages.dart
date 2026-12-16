import 'package:flutter/material.dart';
import '../../data/datasources/dummy_orders_store.dart';

// Assisted-by: Antigravity:gemini-4-hydrogen (2026-12-17)
void showOrderStatusPickerSheet(
  BuildContext context, {
  required Map<String, dynamic> order,
  required bool isEmployee,
}) {
  final current = order['status'] as String? ?? 'Diproses';
  final options = <Map<String, dynamic>>[
    {
      'status': 'Diproses',
      'label': 'Diproses',
      'desc': 'Ikan sedang disiapkan dan ditimbang',
      'bg': const Color(0xFFE0F2FE),
      'color': const Color(0xFF0369A1),
    },
    {
      'status': 'Menunggu',
      'label': 'Menunggu Diambil',
      'desc': 'Sudah siap, menunggu diambil oleh pelanggan',
      'bg': const Color(0xFFFFF2D6),
      'color': const Color(0xFFB87A14),
    },
    {
      'status': 'Selesai',
      'label': 'Selesai',
      'desc': 'Sudah diambil pelanggan & pembayaran lunas',
      'bg': const Color(0xFFD6F7DF),
      'color': const Color(0xFF1B6B3A),
    },
    if (!isEmployee)
      {
        'status': 'Dibatalkan',
        'label': 'Dibatalkan',
        'desc': 'Pesanan dibatalkan dan stok dikembalikan',
        'bg': const Color(0xFFFFE2E2),
        'color': const Color(0xFFC93B3B),
      },
  ];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pilih Status • ${order['name']}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF14452F),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Status saat ini: $current',
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 14),
          ...options.map((opt) {
            final value = opt['status'] as String;
            final isCurrent = value == current;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(sheetCtx);
                  DummyOrdersStore.instance.updateStatus(order, value);
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        'Status pesanan ${order['name']} diubah ke ${opt['label']}',
                      ),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? (opt['bg'] as Color).withValues(alpha: 0.45)
                        : const Color(0xFFF3F9F5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isCurrent
                          ? (opt['color'] as Color)
                          : const Color(0xFFE0EFE5),
                      width: isCurrent ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opt['label'] as String,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF14452F),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              opt['desc'] as String,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isCurrent)
                        Icon(
                          Icons.check_circle,
                          size: 20,
                          color: opt['color'] as Color,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    ),
  );
}

class OrderDetailPage extends StatelessWidget {
  final Map<String, dynamic> order;
  final bool isEmployee;

  const OrderDetailPage({
    super.key,
    required this.order,
    this.isEmployee = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DummyOrdersStore.instance,
      builder: (context, _) {
        final String status = order['status'] ?? 'Diproses';
        final String orderNumber = order['orderNumber'] ?? '#ORD-2026-1201';
        final String orderDate = order['orderDate'] ?? '17 Des 2026, 09:15 WIB';
        final String customerName = order['name'] ?? 'Budi Santoso';
        final String customerType = order['customerType'] ?? 'Pelanggan Tetap';
        final String phone = order['phone'] ?? '+62 812-9876-5432';
        final String weight = order['weight'] ?? '20 kg';
        final String total = order['total'] ?? 'Rp500.000';
        final String unitPrice = order['unitPrice'] ?? 'Rp25.000';
        final String productName = order['productName'] ?? 'Ikan Lele Segar';
        final String productDetail =
            order['productDetail'] ?? 'Grade Konsumsi (8-10 ekor / kg)';
        final String productTag = productName.contains('Beku')
            ? 'Beku'
            : (productName.contains('Nugget') || productName.contains('Rolade'))
                ? 'Olahan'
                : 'Segar';
        final String paymentMethod = order['paymentMethod'] ?? 'Transfer Bank BCA';
        final String paymentBadge = order['paymentBadge'] ?? 'Lunas';
        final String paymentStatus = order['paymentStatus'] ?? 'Terbayar Penuh';

        Color statusBg = const Color(0xFFE0F2FE);
        Color statusColor = const Color(0xFF0369A1);
        String statusLabel = status;
        if (status == 'Diproses') {
          statusLabel = 'Sedang Diproses';
        } else if (status == 'Menunggu') {
          statusBg = const Color(0xFFFFF2D6);
          statusColor = const Color(0xFFB87A14);
          statusLabel = 'Menunggu Diambil';
        } else if (status == 'Selesai') {
          statusBg = const Color(0xFFD6F7DF);
          statusColor = const Color(0xFF1B6B3A);
        } else if (status == 'Dibatalkan') {
          statusBg = const Color(0xFFFFE2E2);
          statusColor = const Color(0xFFC93B3B);
        }

        Color payBg = const Color(0xFFD6F7DF);
        Color payColor = const Color(0xFF1B6B3A);
        if (paymentBadge == 'Belum Lunas') {
          payBg = const Color(0xFFFFF2D6);
          payColor = const Color(0xFFB87A14);
        } else if (paymentBadge == 'Dibatalkan') {
          payBg = const Color(0xFFFFE2E2);
          payColor = const Color(0xFFC93B3B);
        }

        return Scaffold(
      backgroundColor: const Color(0xFFF3FBF5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3FBF5),
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFE5F3EA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Color(0xFF14452F),
                size: 20,
              ),
            ),
          ),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detail Pesanan',
              style: TextStyle(
                color: Color(0xFF14452F),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'LeleQu',
              style: TextStyle(color: Colors.black54, fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Rincian transaksi pesanan pelanggan'),
                ),
              );
            },
            icon: const Icon(
              Icons.help_outline,
              color: Color(0xFF14452F),
              size: 22,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          children: [
            // Kartu Nomor Order
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0EFE5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'NOMOR ORDER',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 3.5,
                              backgroundColor: statusColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              statusLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    orderNumber,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14452F),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: Colors.black54,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Tanggal: $orderDate',
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Kartu Data Pelanggan
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0EFE5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 16,
                            color: Color(0xFF14452F),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'DATA PELANGGAN',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF6EE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          customerType,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1B6B3A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    customerName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14452F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    phone,
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Membuka WhatsApp $customerName...',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.chat_outlined, size: 16),
                          label: const Text(
                            'Chat WA',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFA9F5BA),
                            foregroundColor: const Color(0xFF14452F),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Menghubungi $customerName...'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.call_outlined, size: 16),
                          label: const Text(
                            'Telepon',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF1F5F3),
                            foregroundColor: const Color(0xFF14452F),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Kartu Jumlah Stok yang Dibeli
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0EFE5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.set_meal_outlined,
                            size: 18,
                            color: Color(0xFF14452F),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Jumlah Stok yang Dibeli',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14452F),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD6F7DF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          productTag,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B6B3A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F9F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                productName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Color(0xFF14452F),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                productDetail,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                'Harga Satuan: $unitPrice / kg',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'Total Kuantitas',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                weight,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF14452F),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Kartu Rincian Struk Pembelian
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE0EFE5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.receipt_outlined,
                            size: 18,
                            color: Color(0xFF14452F),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Rincian Struk Pembelian',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14452F),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: payBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          paymentBadge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: payColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subtotal ($weight × $unitPrice)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        total,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14452F),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Metode Pembayaran',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      Text(
                        paymentMethod,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14452F),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Status Pembayaran',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: payBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          paymentStatus,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: payColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: Color(0xFFE0EFE5)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Jumlah Bayaran',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14452F),
                        ),
                      ),
                      Text(
                        total,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14452F),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Tombol Perbarui Status, Bagikan Nota & Batalkan Pesanan
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => showOrderStatusPickerSheet(
                  context,
                  order: order,
                  isEmployee: isEmployee,
                ),
                icon: const Icon(Icons.sync_alt_rounded, size: 18),
                label: const Text(
                  'Perbarui Status Pesanan',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B6B3A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nota pesanan siap dibagikan!'),
                    ),
                  );
                },
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const Text(
                  'Bagikan Nota',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF113D29),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            if (!isEmployee && status != 'Selesai' && status != 'Dibatalkan') ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    DummyOrdersStore.instance.updateStatus(order, 'Dibatalkan');
                  },
                  icon: const Icon(
                    Icons.cancel_outlined,
                    size: 18,
                    color: Color(0xFFC93B3B),
                  ),
                  label: const Text(
                    'Batalkan Pesanan',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC93B3B),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFF3F6F4),
                    side: const BorderSide(color: Color(0xFFE0E6E2)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
      },
    );
  }
}
