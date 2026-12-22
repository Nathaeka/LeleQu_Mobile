import 'package:flutter/material.dart';
import '../../data/datasources/dummy_orders_store.dart';

class CreateOrderPage extends StatefulWidget {
  const CreateOrderPage({super.key});

  @override
  State<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends State<CreateOrderPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _weightController = TextEditingController(
    text: '10',
  );
  final TextEditingController _priceController = TextEditingController(
    text: '25000',
  );
  final TextEditingController _dpController = TextEditingController(
    text: '100000',
  );

  String _productType = 'Lele Segar';
  String _frozenSize = 'Sedang (8-9 ekor/kg)';
  String _paymentMethod = 'Tunai / COD';
  String _paymentStatus = 'Belum Lunas';
  DateTime _pickupDate = DateTime(2026, 12, 17);
  TimeOfDay _pickupTime = const TimeOfDay(hour: 16, minute: 30);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _weightController.dispose();
    _priceController.dispose();
    _dpController.dispose();
    super.dispose();
  }

  double get _parsedWeight =>
      double.tryParse(_weightController.text.replaceAll(',', '.').trim()) ?? 0;

  String _formatWeight(double w) {
    if (w == w.roundToDouble()) {
      return '${w.toInt()}';
    }
    return w.toStringAsFixed(1);
  }

  void _adjustWeight(double delta) {
    final next = (_parsedWeight + delta).clamp(1.0, 9999.0);
    setState(() {
      _weightController.text = _formatWeight(next);
    });
  }

  String _formatDateLabel(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  String _formatTimeLabel(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m WIB';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _pickupDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _pickupDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _pickupTime,
    );
    if (picked != null) {
      setState(() => _pickupTime = picked);
    }
  }

  String _selectedProductDisplay() {
    if (_productType == 'Lele Beku') {
      final shortSize = _frozenSize.split(' ').first;
      return 'Lele Beku ($shortSize)';
    }
    return _productType;
  }

  String _selectedProductDetail() {
    switch (_productType) {
      case 'Lele Segar':
        return 'Grade Konsumsi (8-10 ekor / kg)';
      case 'Lele Beku':
        return 'Beku Vakum · Ukuran $_frozenSize';
      case 'Nugget Lele':
        return 'Olahan Siap Goreng (Kemasan 500g)';
      case 'Rolade Lele':
        return 'Olahan Siap Saji (Kemasan Roll)';
      default:
        return 'Produk LeleQu';
    }
  }

  String _formatRupiah(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return 'Rp$buffer';
  }

  @override
  Widget build(BuildContext context) {
    final double weight = _parsedWeight;
    final String weightLabel = _formatWeight(weight);
    final int pricePerKg = int.tryParse(_priceController.text.trim()) ?? 0;
    final int subtotal = (weight * pricePerKg).round();
    final int totalOrder = subtotal;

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
              'Buat Pesanan',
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
            onPressed: () {},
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
            // Banner Info Pesanan via WhatsApp
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF6EE),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFCDE8D6)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.chat_outlined, size: 18, color: Color(0xFF1B6B3A)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pesanan online diterima via WhatsApp. Catat di sini agar langsung masuk ke daftar kerja Pegawai.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF14452F),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Langkah 1/4: Data Pelanggan
            _buildStepCard(
              icon: Icons.person_outline,
              title: 'Data Pelanggan',
              stepLabel: 'Langkah 1/4',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nama Pemesan / Mitra',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF14452F),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'Masukkan nama pemesan / mitra (mis. Budi Santoso)',
                      hintStyle: const TextStyle(fontSize: 13, color: Colors.black38),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.cancel_outlined, size: 18),
                        onPressed: () => _nameController.clear(),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF3F9F5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Nomor WhatsApp Aktif',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF14452F),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintText: '812-3456-7890',
                      hintStyle: const TextStyle(fontSize: 13, color: Colors.black38),
                      prefixIcon: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        child: Text(
                          '+62',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF14452F),
                          ),
                        ),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF3F9F5),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Langkah 2/4: Rincian Pesanan
            _buildStepCard(
              icon: Icons.set_meal_outlined,
              title: 'Rincian Pesanan',
              stepLabel: 'Langkah 2/4',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Bobot Total (Kg)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF14452F),
                        ),
                      ),
                      Text(
                        'Toleransi susut 1%',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF2E7D4F),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildWeightStepButton(
                        icon: Icons.remove,
                        onTap: () => _adjustWeight(-1),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _weightController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF14452F),
                          ),
                          decoration: InputDecoration(
                            hintText: '0',
                            suffixText: 'KG',
                            suffixStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black54,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFEAF6EE),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildWeightStepButton(
                        icon: Icons.add,
                        onTap: () => _adjustWeight(1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Jenis Produk',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF14452F),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildProductChip('Lele Segar'),
                      const SizedBox(width: 10),
                      _buildProductChip('Lele Beku'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildProductChip('Nugget Lele'),
                      const SizedBox(width: 10),
                      _buildProductChip('Rolade Lele'),
                    ],
                  ),
                  if (_productType == 'Lele Beku') ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Pilih Ukuran Lele Beku',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF14452F),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        'Kecil (10-12 ekor/kg)',
                        'Sedang (8-9 ekor/kg)',
                        'Besar (5-6 ekor/kg)',
                      ].map((sizeLabel) {
                        final selected = _frozenSize == sizeLabel;
                        return ChoiceChip(
                          label: Text(sizeLabel),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _frozenSize = sizeLabel),
                          selectedColor: const Color(0xFF113D29),
                          backgroundColor: const Color(0xFFF3F9F5),
                          labelStyle: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : const Color(0xFF14452F),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Langkah 3/4: Jadwal Pengambilan
            _buildStepCard(
              icon: Icons.calendar_today_outlined,
              title: 'Jadwal Pengambilan',
              stepLabel: 'Langkah 3/4',
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tanggal',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 4),
                            InkWell(
                              onTap: _pickDate,
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F9F5),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _formatDateLabel(_pickupDate),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF14452F),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Target Jam Ambil',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 4),
                            InkWell(
                              onTap: _pickTime,
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F9F5),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _formatTimeLabel(_pickupTime),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF14452F),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF6EE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 15,
                          color: Color(0xFF1B6B3A),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Jadwal ideal panen lele segar siap diambil langsung di kolam.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF1D4D36),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Langkah 4/4: Pembayaran
            _buildStepCard(
              icon: Icons.payments_outlined,
              title: 'Pembayaran',
              stepLabel: 'Langkah 4/4',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F9F5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Harga Satuan Per Kg',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF14452F),
                                ),
                              ),
                              Text(
                                'Harga panen standar kolam',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'Rp ',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF14452F),
                          ),
                        ),
                        SizedBox(
                          width: 85,
                          child: TextField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14452F),
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 8,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const Text(
                          ' /kg',
                          style: TextStyle(fontSize: 11, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subtotal ($weightLabel kg × ${_formatRupiah(pricePerKg)})',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                      Text(
                        _formatRupiah(subtotal),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF14452F),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF113D29),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TOTAL PESANAN',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFFCDE8D8),
                              ),
                            ),
                            Text(
                              _formatRupiah(totalOrder),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF287A4E),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '$weightLabel KG',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Siap Panen',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFFBDF5C8),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Metode Pembayaran',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF14452F),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildMethodCard('Tunai / COD', Icons.payments_outlined),
                      const SizedBox(width: 8),
                      _buildMethodCard(
                        'Transfer Bank',
                        Icons.account_balance_outlined,
                      ),
                      const SizedBox(width: 8),
                      _buildMethodCard('QRIS', Icons.qr_code_2),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Status Pembayaran',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF14452F),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Belum Lunas', 'Uang DP', 'Lunas'].map((st) {
                      final bool isSelected = _paymentStatus == st;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _paymentStatus = st),
                          child: Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF1B6B3A)
                                  : const Color(0xFFF3F9F5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              st,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF14452F),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  if (_paymentStatus == 'Uang DP') ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F9F5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Text(
                            'Nominal DP Diterima:',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'Rp ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF14452F),
                            ),
                          ),
                          SizedBox(
                            width: 90,
                            child: TextField(
                              controller: _dpController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B6B3A),
                              ),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Tombol Konfirmasi & Simpan Draf
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final customerName = _nameController.text.trim();
                  if (customerName.isEmpty || weight <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Isi nama pemesan dan total kg (> 0) terlebih dahulu.',
                        ),
                      ),
                    );
                    return;
                  }
                  final rawPhone = _phoneController.text.trim();
                  final phone =
                      rawPhone.isEmpty ? '+62 812-0000-0000' : '+62 $rawPhone';
                  final seq = DummyOrdersStore.instance.nextSequenceNumber;
                  final productName = _selectedProductDisplay();
                  final productDetail = _selectedProductDetail();
                  final methodLabel = _paymentMethod == 'Tunai / COD'
                      ? 'COD / Cash'
                      : _paymentMethod;
                  final payBadge = _paymentStatus;
                  final dpNum =
                      int.tryParse(_dpController.text.trim()) ?? 0;
                  final payStatusText = _paymentStatus == 'Lunas'
                      ? 'Terbayar Penuh'
                      : _paymentStatus == 'Uang DP'
                          ? 'DP ${_formatRupiah(dpNum)}'
                          : 'Bayar saat Ambil';

                  Navigator.pop(context, {
                    'orderNumber': '#ORD-2026-$seq',
                    'orderDate':
                        '${_formatDateLabel(_pickupDate)}, ${_formatTimeLabel(_pickupTime)}',
                    'name': customerName,
                    'category': productName,
                    'customerType': 'Pesanan WhatsApp',
                    'phone': phone,
                    'weight': '$weightLabel kg',
                    'total': _formatRupiah(totalOrder),
                    'pricePerKg': '${_formatRupiah(pricePerKg)}/kg',
                    'unitPrice': _formatRupiah(pricePerKg),
                    'productName': productName,
                    'productDetail': productDetail,
                    'paymentMethod': methodLabel,
                    'paymentBadge': payBadge,
                    'paymentStatus': payStatusText,
                    'dpAmount': _paymentStatus == 'Uang DP' ? dpNum : 0,
                    'schedule':
                        '${_formatDateLabel(_pickupDate)} • ${_formatTimeLabel(_pickupTime)}',
                    'status': 'Diproses',
                    'isNew': true,
                    'icon': Icons.chat_outlined,
                  });
                },
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text(
                  'Konfirmasi Pesanan',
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
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Draf pesanan disimpan')),
                  );
                },
                icon: const Icon(Icons.bookmark_border, size: 18),
                label: const Text(
                  'Simpan Draf Pesanan',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFE5EFE9),
                  foregroundColor: const Color(0xFF14452F),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard({
    required IconData icon,
    required String title,
    required String stepLabel,
    required Widget child,
  }) {
    return Container(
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
              Row(
                children: [
                  Icon(icon, size: 18, color: const Color(0xFF14452F)),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF14452F),
                    ),
                  ),
                ],
              ),
              Text(
                stepLabel,
                style: const TextStyle(fontSize: 11, color: Colors.black45),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildWeightStepButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 44,
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFFEAF6EE),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: const Color(0xFF14452F)),
      ),
    );
  }

  Widget _buildProductChip(String label) {
    final bool isSelected = _productType == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _productType = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF113D29)
                : const Color(0xFFEAF6EE),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : const Color(0xFF14452F),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMethodCard(String label, IconData icon) {
    final bool isSelected = _paymentMethod == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _paymentMethod = label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF113D29)
                : const Color(0xFFF3F9F5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : const Color(0xFF14452F),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : const Color(0xFF14452F),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
