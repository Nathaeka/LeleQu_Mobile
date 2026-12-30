import { BadRequestException, Injectable } from '@nestjs/common';
import {
  OrderStatus,
  PaymentMethod,
  PaymentStatus,
  PondHealthStatus,
  ProductType,
} from '@prisma/client';
import * as ExcelJS from 'exceljs';
import { PrismaService } from '../prisma/prisma.service';

const MONTH_NAMES_ID = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const RUPIAH_FORMAT = '"Rp"#,##0';
const WEIGHT_FORMAT = '#,##0.00';
const INT_FORMAT = '#,##0';

const HEADER_FILL: ExcelJS.Fill = {
  type: 'pattern',
  pattern: 'solid',
  fgColor: { argb: 'FF184D35' },
};

const SUBHEADER_FILL: ExcelJS.Fill = {
  type: 'pattern',
  pattern: 'solid',
  fgColor: { argb: 'FFDDF3E4' },
};

const TOTAL_FILL: ExcelJS.Fill = {
  type: 'pattern',
  pattern: 'solid',
  fgColor: { argb: 'FFE7F2EB' },
};

const THIN_BORDER: Partial<ExcelJS.Borders> = {
  top: { style: 'thin', color: { argb: 'FFD1D5DB' } },
  left: { style: 'thin', color: { argb: 'FFD1D5DB' } },
  bottom: { style: 'thin', color: { argb: 'FFD1D5DB' } },
  right: { style: 'thin', color: { argb: 'FFD1D5DB' } },
};

@Injectable()
export class MonthlyRecapExcelService {
  constructor(private readonly prisma: PrismaService) {}

  async generateMonthlyRecap(
    year: number,
    month: number,
  ): Promise<{ buffer: Buffer; filename: string }> {
    if (!Number.isInteger(year) || year < 2000 || year > 2100) {
      throw new BadRequestException('Parameter year tidak valid (2000-2100).');
    }
    if (!Number.isInteger(month) || month < 1 || month > 12) {
      throw new BadRequestException('Parameter month tidak valid (1-12).');
    }

    const startDate = new Date(year, month - 1, 1);
    const endDate = new Date(year, month, 1);
    const monthLabel = `${MONTH_NAMES_ID[month - 1]} ${year}`;
    const monthPadded = String(month).padStart(2, '0');
    const filename = `rekap-bulanan-lelequ-${year}-${monthPadded}.xlsx`;

    const [orders, harvests, stockMutations, monitoringLogs] =
      await Promise.all([
        this.prisma.order.findMany({
          where: {
            status: OrderStatus.SELESAI,
            createdAt: { gte: startDate, lt: endDate },
          },
          orderBy: { createdAt: 'asc' },
        }),
        this.prisma.harvest.findMany({
          where: {
            harvestDate: { gte: startDate, lt: endDate },
          },
          include: {
            pond: { select: { code: true, name: true } },
            period: { select: { periodNumber: true } },
            officer: { select: { fullName: true } },
          },
          orderBy: { harvestDate: 'asc' },
        }),
        this.prisma.stockMutation.findMany({
          where: {
            createdAt: { gte: startDate, lt: endDate },
          },
          include: {
            order: { select: { orderNumber: true } },
            createdBy: { select: { fullName: true } },
          },
          orderBy: { createdAt: 'asc' },
        }),
        this.prisma.monitoringLog.findMany({
          where: {
            recordedAt: { gte: startDate, lt: endDate },
          },
          include: {
            pond: { select: { id: true, code: true, name: true } },
          },
          orderBy: { recordedAt: 'asc' },
        }),
      ]);

    const workbook = new ExcelJS.Workbook();
    workbook.creator = 'LeleQu';
    workbook.created = new Date();

    const summarySheet = workbook.addWorksheet('Ringkasan');
    const financeSheet = workbook.addWorksheet('Keuangan');
    const salesSheet = workbook.addWorksheet('Penjualan');
    const harvestSheet = workbook.addWorksheet('Panen');
    const stockSheet = workbook.addWorksheet('Mutasi Stok');
    const opsSheet = workbook.addWorksheet('Operasional Kolam');

    const lastOrderRow = this.buildSalesSheet(salesSheet, orders);
    const lastHarvestRow = this.buildHarvestSheet(harvestSheet, harvests);
    const lastStockRow = this.buildStockSheet(stockSheet, stockMutations);
    const lastOpsRow = this.buildOpsSheet(opsSheet, monitoringLogs);

    this.buildFinanceSheet(financeSheet, monthLabel, orders.length, lastOrderRow);
    this.buildSummarySheet(summarySheet, monthLabel, {
      orderCount: orders.length,
      lastOrderRow,
      harvestCount: harvests.length,
      lastHarvestRow,
      stockCount: stockMutations.length,
      lastStockRow,
      opsCount: lastOpsRow >= 2 ? lastOpsRow - 1 : 0,
      lastOpsRow,
    });

    this.applyFontToWorkbook(workbook, 'Times New Roman');

    const arrayBuffer = await workbook.xlsx.writeBuffer();
    return {
      buffer: Buffer.from(arrayBuffer),
      filename,
    };
  }

  private applyFontToWorkbook(workbook: ExcelJS.Workbook, fontName: string) {
    workbook.eachSheet((sheet) => {
      sheet.eachRow({ includeEmpty: false }, (row) => {
        row.eachCell({ includeEmpty: false }, (cell) => {
          cell.font = { ...cell.font, name: fontName };
        });
      });
    });
  }

  private formatDate(date: Date): string {
    const d = String(date.getDate()).padStart(2, '0');
    const m = String(date.getMonth() + 1).padStart(2, '0');
    const y = date.getFullYear();
    return `${d}/${m}/${y}`;
  }

  private styleHeaderRow(row: ExcelJS.Row) {
    row.eachCell((cell) => {
      cell.fill = HEADER_FILL;
      cell.font = { bold: true, color: { argb: 'FFFFFFFF' }, size: 11 };
      cell.alignment = { vertical: 'middle', horizontal: 'center' };
      cell.border = THIN_BORDER;
    });
    row.height = 24;
  }

  private styleTotalRow(row: ExcelJS.Row) {
    row.eachCell((cell) => {
      cell.fill = TOTAL_FILL;
      cell.font = { bold: true, size: 11 };
      cell.border = THIN_BORDER;
    });
    row.height = 22;
  }

  private applyBorders(sheet: ExcelJS.Worksheet, startRow: number, endRow: number, colCount: number) {
    for (let r = startRow; r <= endRow; r++) {
      const row = sheet.getRow(r);
      for (let c = 1; c <= colCount; c++) {
        row.getCell(c).border = THIN_BORDER;
      }
    }
  }

  private autoFitColumns(sheet: ExcelJS.Worksheet, minWidth = 12, maxWidth = 40) {
    sheet.columns.forEach((column) => {
      let maxLen = minWidth;
      column.eachCell?.({ includeEmpty: false }, (cell) => {
        const val = cell.value;
        let text = '';
        if (val != null) {
          if (typeof val === 'object' && 'formula' in val) {
            text = 'Rp100.000.000';
          } else {
            text = String(val);
          }
        }
        if (text.length + 3 > maxLen) {
          maxLen = text.length + 3;
        }
      });
      column.width = Math.min(maxLen, maxWidth);
    });
  }

  private buildSalesSheet(
    sheet: ExcelJS.Worksheet,
    orders: Array<{
      createdAt: Date;
      orderNumber: string;
      customerName: string;
      productType: ProductType;
      weightKg: number;
      pricePerKg: number;
      totalAmount: number;
      dpAmount: number;
      paymentMethod: PaymentMethod;
      paymentStatus: PaymentStatus;
    }>,
  ): number {
    sheet.addRow([
      'No',
      'Tanggal',
      'No. Order',
      'Pelanggan',
      'Produk',
      'Berat (kg)',
      'Harga/kg (Rp)',
      'Total (Rp)',
      'DP (Rp)',
      'Sisa Tagihan (Rp)',
      'Metode Bayar',
      'Status Bayar',
    ]);
    this.styleHeaderRow(sheet.getRow(1));

    orders.forEach((order, index) => {
      const rowNum = index + 2;
      const row = sheet.addRow([
        index + 1,
        this.formatDate(order.createdAt),
        order.orderNumber,
        order.customerName,
        order.productType,
        order.weightKg,
        order.pricePerKg,
        order.totalAmount,
        order.dpAmount,
        { formula: `IF(L${rowNum}="LUNAS",0,MAX(0,H${rowNum}-I${rowNum}))` },
        order.paymentMethod,
        order.paymentStatus,
      ]);

      row.getCell(6).numFmt = WEIGHT_FORMAT;
      row.getCell(7).numFmt = RUPIAH_FORMAT;
      row.getCell(8).numFmt = RUPIAH_FORMAT;
      row.getCell(9).numFmt = RUPIAH_FORMAT;
      row.getCell(10).numFmt = RUPIAH_FORMAT;
    });

    const lastDataRow = orders.length + 1;
    if (orders.length > 0) {
      const totalRow = sheet.addRow([
        '',
        '',
        '',
        '',
        'TOTAL',
        { formula: `SUM(F2:F${lastDataRow})` },
        '',
        { formula: `SUM(H2:H${lastDataRow})` },
        { formula: `SUM(I2:I${lastDataRow})` },
        { formula: `SUM(J2:J${lastDataRow})` },
        '',
        '',
      ]);
      totalRow.getCell(6).numFmt = WEIGHT_FORMAT;
      totalRow.getCell(8).numFmt = RUPIAH_FORMAT;
      totalRow.getCell(9).numFmt = RUPIAH_FORMAT;
      totalRow.getCell(10).numFmt = RUPIAH_FORMAT;
      this.applyBorders(sheet, 2, lastDataRow, 12);
      this.styleTotalRow(totalRow);
    }

    this.autoFitColumns(sheet);
    return lastDataRow;
  }

  private buildHarvestSheet(
    sheet: ExcelJS.Worksheet,
    harvests: Array<{
      harvestDate: Date;
      pond: { code: string; name: string };
      period: { periodNumber: number } | null;
      fishCount: number;
      weightKg: number;
      harvestType: string;
      confirmationStatus: string;
      officer: { fullName: string };
      notes: string | null;
    }>,
  ): number {
    sheet.addRow([
      'No',
      'Tanggal',
      'Kolam',
      'Periode',
      'Jumlah Ekor',
      'Berat (kg)',
      'Jenis Panen',
      'Status Konfirmasi',
      'Petugas',
      'Catatan',
    ]);
    this.styleHeaderRow(sheet.getRow(1));

    harvests.forEach((h, index) => {
      const row = sheet.addRow([
        index + 1,
        this.formatDate(h.harvestDate),
        `${h.pond.code} - ${h.pond.name}`,
        h.period ? `Periode ${h.period.periodNumber}` : '-',
        h.fishCount,
        h.weightKg,
        h.harvestType,
        h.confirmationStatus,
        h.officer.fullName,
        h.notes ?? '',
      ]);
      row.getCell(5).numFmt = INT_FORMAT;
      row.getCell(6).numFmt = WEIGHT_FORMAT;
    });

    const lastDataRow = harvests.length + 1;
    if (harvests.length > 0) {
      const totalRow = sheet.addRow([
        '',
        '',
        '',
        'TOTAL',
        { formula: `SUM(E2:E${lastDataRow})` },
        { formula: `SUM(F2:F${lastDataRow})` },
        '',
        '',
        '',
        '',
      ]);
      totalRow.getCell(5).numFmt = INT_FORMAT;
      totalRow.getCell(6).numFmt = WEIGHT_FORMAT;
      this.applyBorders(sheet, 2, lastDataRow, 10);
      this.styleTotalRow(totalRow);
    }

    this.autoFitColumns(sheet);
    return lastDataRow;
  }

  private buildStockSheet(
    sheet: ExcelJS.Worksheet,
    mutations: Array<{
      createdAt: Date;
      type: string;
      title: string;
      weightKg: number;
      order: { orderNumber: string } | null;
      createdBy: { fullName: string } | null;
    }>,
  ): number {
    sheet.addRow([
      'No',
      'Tanggal',
      'Tipe',
      'Keterangan',
      'No. Order',
      'Berat (kg)',
      'Petugas',
    ]);
    this.styleHeaderRow(sheet.getRow(1));

    mutations.forEach((m, index) => {
      const row = sheet.addRow([
        index + 1,
        this.formatDate(m.createdAt),
        m.type,
        m.title,
        m.order?.orderNumber ?? '-',
        m.weightKg,
        m.createdBy?.fullName ?? '-',
      ]);
      row.getCell(6).numFmt = WEIGHT_FORMAT;
    });

    const lastDataRow = mutations.length + 1;
    if (mutations.length > 0) {
      const totalRow = sheet.addRow([
        '',
        '',
        '',
        '',
        'TOTAL',
        { formula: `SUM(F2:F${lastDataRow})` },
        '',
      ]);
      totalRow.getCell(6).numFmt = WEIGHT_FORMAT;
      this.applyBorders(sheet, 2, lastDataRow, 7);
      this.styleTotalRow(totalRow);
    }

    this.autoFitColumns(sheet);
    return lastDataRow;
  }

  private buildOpsSheet(
    sheet: ExcelJS.Worksheet,
    logs: Array<{
      pond: { id: string; code: string; name: string };
      waterTempC: number;
      waterPh: number;
      feedAmountKg: number;
      mortalityCount: number;
      resultStatus: PondHealthStatus;
    }>,
  ): number {
    sheet.addRow([
      'Kode Kolam',
      'Nama Kolam',
      'Jumlah Cek',
      'Rata-rata Suhu (°C)',
      'Rata-rata pH',
      'Total Pakan (kg)',
      'Total Mortalitas (ekor)',
      'Jumlah Kondisi Attention',
    ]);
    this.styleHeaderRow(sheet.getRow(1));

    const grouped = new Map<
      string,
      {
        code: string;
        name: string;
        count: number;
        tempSum: number;
        phSum: number;
        feedSum: number;
        mortalitySum: number;
        attentionCount: number;
      }
    >();

    for (const log of logs) {
      const current = grouped.get(log.pond.id) ?? {
        code: log.pond.code,
        name: log.pond.name,
        count: 0,
        tempSum: 0,
        phSum: 0,
        feedSum: 0,
        mortalitySum: 0,
        attentionCount: 0,
      };
      current.count += 1;
      current.tempSum += log.waterTempC;
      current.phSum += log.waterPh;
      current.feedSum += log.feedAmountKg;
      current.mortalitySum += log.mortalityCount;
      if (log.resultStatus === PondHealthStatus.ATTENTION) {
        current.attentionCount += 1;
      }
      grouped.set(log.pond.id, current);
    }

    const items = Array.from(grouped.values()).sort((a, b) =>
      a.code.localeCompare(b.code),
    );

    items.forEach((item) => {
      const row = sheet.addRow([
        item.code,
        item.name,
        item.count,
        Number((item.tempSum / item.count).toFixed(2)),
        Number((item.phSum / item.count).toFixed(2)),
        Number(item.feedSum.toFixed(2)),
        item.mortalitySum,
        item.attentionCount,
      ]);
      row.getCell(3).numFmt = INT_FORMAT;
      row.getCell(4).numFmt = WEIGHT_FORMAT;
      row.getCell(5).numFmt = WEIGHT_FORMAT;
      row.getCell(6).numFmt = WEIGHT_FORMAT;
      row.getCell(7).numFmt = INT_FORMAT;
      row.getCell(8).numFmt = INT_FORMAT;
    });

    const lastDataRow = items.length + 1;
    if (items.length > 0) {
      const totalRow = sheet.addRow([
        '',
        'TOTAL',
        { formula: `SUM(C2:C${lastDataRow})` },
        '',
        '',
        { formula: `SUM(F2:F${lastDataRow})` },
        { formula: `SUM(G2:G${lastDataRow})` },
        { formula: `SUM(H2:H${lastDataRow})` },
      ]);
      totalRow.getCell(3).numFmt = INT_FORMAT;
      totalRow.getCell(6).numFmt = WEIGHT_FORMAT;
      totalRow.getCell(7).numFmt = INT_FORMAT;
      totalRow.getCell(8).numFmt = INT_FORMAT;
      this.applyBorders(sheet, 2, lastDataRow, 8);
      this.styleTotalRow(totalRow);
    }

    this.autoFitColumns(sheet);
    return lastDataRow;
  }

  private buildFinanceSheet(
    sheet: ExcelJS.Worksheet,
    monthLabel: string,
    orderCount: number,
    lastOrderRow: number,
  ) {
    const titleRow = sheet.addRow([`REKAP KEUANGAN (ORDER SELESAI) - ${monthLabel}`]);
    titleRow.font = { bold: true, size: 13, color: { argb: 'FF14452F' } };
    sheet.addRow([]);

    const hasOrders = orderCount > 0;
    const statusRange = `Penjualan!L2:L${lastOrderRow}`;
    const methodRange = `Penjualan!K2:K${lastOrderRow}`;
    const productRange = `Penjualan!E2:E${lastOrderRow}`;
    const weightRange = `Penjualan!F2:F${lastOrderRow}`;
    const totalRange = `Penjualan!H2:H${lastOrderRow}`;
    const dpRange = `Penjualan!I2:I${lastOrderRow}`;
    const remainingRange = `Penjualan!J2:J${lastOrderRow}`;

    // Tabel A: Status Pembayaran
    const sectionA = sheet.addRow(['A. Rekap Status Pembayaran']);
    sectionA.font = { bold: true, size: 11, color: { argb: 'FF14452F' } };
    const headerA = sheet.addRow([
      'Status Bayar',
      'Jumlah Order',
      'Total Nilai (Rp)',
      'DP (Rp)',
      'Sisa Tagihan (Rp)',
    ]);
    this.styleHeaderRow(headerA);

    const paymentStatuses = [
      PaymentStatus.LUNAS,
      PaymentStatus.UANG_DP,
      PaymentStatus.BELUM_LUNAS,
    ];
    const startA = headerA.number + 1;
    paymentStatuses.forEach((st) => {
      const row = sheet.addRow([
        st,
        hasOrders ? { formula: `COUNTIF(${statusRange},"${st}")` } : 0,
        hasOrders ? { formula: `SUMIF(${statusRange},"${st}",${totalRange})` } : 0,
        hasOrders ? { formula: `SUMIF(${statusRange},"${st}",${dpRange})` } : 0,
        hasOrders ? { formula: `SUMIF(${statusRange},"${st}",${remainingRange})` } : 0,
      ]);
      row.getCell(2).numFmt = INT_FORMAT;
      row.getCell(3).numFmt = RUPIAH_FORMAT;
      row.getCell(4).numFmt = RUPIAH_FORMAT;
      row.getCell(5).numFmt = RUPIAH_FORMAT;
    });
    const endA = startA + paymentStatuses.length - 1;
    this.applyBorders(sheet, startA, endA, 5);
    const totalA = sheet.addRow([
      'TOTAL',
      { formula: `SUM(B${startA}:B${endA})` },
      { formula: `SUM(C${startA}:C${endA})` },
      { formula: `SUM(D${startA}:D${endA})` },
      { formula: `SUM(E${startA}:E${endA})` },
    ]);
    totalA.getCell(2).numFmt = INT_FORMAT;
    totalA.getCell(3).numFmt = RUPIAH_FORMAT;
    totalA.getCell(4).numFmt = RUPIAH_FORMAT;
    totalA.getCell(5).numFmt = RUPIAH_FORMAT;
    this.styleTotalRow(totalA);

    sheet.addRow([]);

    // Tabel B: Metode Pembayaran
    const sectionB = sheet.addRow(['B. Breakdown Metode Pembayaran']);
    sectionB.font = { bold: true, size: 11, color: { argb: 'FF14452F' } };
    const headerB = sheet.addRow(['Metode Bayar', 'Jumlah Order', 'Total Nilai (Rp)']);
    this.styleHeaderRow(headerB);

    const methods = [
      PaymentMethod.CASH,
      PaymentMethod.TRANSFER_BANK,
      PaymentMethod.QRIS,
      PaymentMethod.COD,
    ];
    const startB = headerB.number + 1;
    methods.forEach((method) => {
      const row = sheet.addRow([
        method,
        hasOrders ? { formula: `COUNTIF(${methodRange},"${method}")` } : 0,
        hasOrders ? { formula: `SUMIF(${methodRange},"${method}",${totalRange})` } : 0,
      ]);
      row.getCell(2).numFmt = INT_FORMAT;
      row.getCell(3).numFmt = RUPIAH_FORMAT;
    });
    const endB = startB + methods.length - 1;
    this.applyBorders(sheet, startB, endB, 3);
    const totalB = sheet.addRow([
      'TOTAL',
      { formula: `SUM(B${startB}:B${endB})` },
      { formula: `SUM(C${startB}:C${endB})` },
    ]);
    totalB.getCell(2).numFmt = INT_FORMAT;
    totalB.getCell(3).numFmt = RUPIAH_FORMAT;
    this.styleTotalRow(totalB);

    sheet.addRow([]);

    // Tabel C: Breakdown per Produk
    const sectionC = sheet.addRow(['C. Breakdown Penjualan per Produk']);
    sectionC.font = { bold: true, size: 11, color: { argb: 'FF14452F' } };
    const headerC = sheet.addRow(['Produk', 'Total Berat (kg)', 'Total Nilai (Rp)']);
    this.styleHeaderRow(headerC);

    const products = [
      ProductType.LELE_SEGAR,
      ProductType.LELE_BEKU,
      ProductType.NUGGET_LELE,
      ProductType.ROLADE_LELE,
    ];
    const startC = headerC.number + 1;
    products.forEach((product) => {
      const row = sheet.addRow([
        product,
        hasOrders ? { formula: `SUMIF(${productRange},"${product}",${weightRange})` } : 0,
        hasOrders ? { formula: `SUMIF(${productRange},"${product}",${totalRange})` } : 0,
      ]);
      row.getCell(2).numFmt = WEIGHT_FORMAT;
      row.getCell(3).numFmt = RUPIAH_FORMAT;
    });
    const endC = startC + products.length - 1;
    this.applyBorders(sheet, startC, endC, 3);
    const totalC = sheet.addRow([
      'TOTAL',
      { formula: `SUM(B${startC}:B${endC})` },
      { formula: `SUM(C${startC}:C${endC})` },
    ]);
    totalC.getCell(2).numFmt = WEIGHT_FORMAT;
    totalC.getCell(3).numFmt = RUPIAH_FORMAT;
    this.styleTotalRow(totalC);

    this.autoFitColumns(sheet);
  }

  private buildSummarySheet(
    sheet: ExcelJS.Worksheet,
    monthLabel: string,
    meta: {
      orderCount: number;
      lastOrderRow: number;
      harvestCount: number;
      lastHarvestRow: number;
      stockCount: number;
      lastStockRow: number;
      opsCount: number;
      lastOpsRow: number;
    },
  ) {
    const titleRow = sheet.addRow([`REKAP BULANAN LELEQU - ${monthLabel}`]);
    titleRow.font = { bold: true, size: 14, color: { argb: 'FF14452F' } };
    const subtitleRow = sheet.addRow(['Cakupan penjualan: Order berstatus SELESAI']);
    subtitleRow.font = { italic: true, size: 10, color: { argb: 'FF4B5563' } };
    sheet.addRow([]);

    const header = sheet.addRow(['Kategori', 'Metrik', 'Nilai']);
    this.styleHeaderRow(header);

    const rows: Array<{
      category: string;
      metric: string;
      value: ExcelJS.CellValue;
      numFmt: string;
    }> = [
      {
        category: 'Keuangan',
        metric: 'Total Pendapatan (Order Selesai)',
        value:
          meta.orderCount > 0
            ? { formula: `SUM(Penjualan!H2:H${meta.lastOrderRow})` }
            : 0,
        numFmt: RUPIAH_FORMAT,
      },
      {
        category: 'Keuangan',
        metric: 'Total DP Tercatat',
        value:
          meta.orderCount > 0
            ? { formula: `SUM(Penjualan!I2:I${meta.lastOrderRow})` }
            : 0,
        numFmt: RUPIAH_FORMAT,
      },
      {
        category: 'Keuangan',
        metric: 'Total Sisa Tagihan',
        value:
          meta.orderCount > 0
            ? { formula: `SUM(Penjualan!J2:J${meta.lastOrderRow})` }
            : 0,
        numFmt: RUPIAH_FORMAT,
      },
      {
        category: 'Penjualan',
        metric: 'Total Transaksi Selesai',
        value:
          meta.orderCount > 0
            ? { formula: `COUNTA(Penjualan!C2:C${meta.lastOrderRow})` }
            : 0,
        numFmt: INT_FORMAT,
      },
      {
        category: 'Penjualan',
        metric: 'Total Berat Terjual (kg)',
        value:
          meta.orderCount > 0
            ? { formula: `SUM(Penjualan!F2:F${meta.lastOrderRow})` }
            : 0,
        numFmt: WEIGHT_FORMAT,
      },
      {
        category: 'Panen',
        metric: 'Total Hasil Panen (kg)',
        value:
          meta.harvestCount > 0
            ? { formula: `SUM(Panen!F2:F${meta.lastHarvestRow})` }
            : 0,
        numFmt: WEIGHT_FORMAT,
      },
      {
        category: 'Panen',
        metric: 'Total Ikan Dipanen (ekor)',
        value:
          meta.harvestCount > 0
            ? { formula: `SUM(Panen!E2:E${meta.lastHarvestRow})` }
            : 0,
        numFmt: INT_FORMAT,
      },
      {
        category: 'Mutasi Stok',
        metric: 'Total Stok Masuk (kg)',
        value:
          meta.stockCount > 0
            ? {
                formula: `SUMIF('Mutasi Stok'!C2:C${meta.lastStockRow},"IN",'Mutasi Stok'!F2:F${meta.lastStockRow})`,
              }
            : 0,
        numFmt: WEIGHT_FORMAT,
      },
      {
        category: 'Mutasi Stok',
        metric: 'Total Stok Keluar (kg)',
        value:
          meta.stockCount > 0
            ? {
                formula: `SUMIF('Mutasi Stok'!C2:C${meta.lastStockRow},"OUT",'Mutasi Stok'!F2:F${meta.lastStockRow})`,
              }
            : 0,
        numFmt: WEIGHT_FORMAT,
      },
      {
        category: 'Operasional Kolam',
        metric: 'Total Pakan Terpakai (kg)',
        value:
          meta.opsCount > 0
            ? { formula: `SUM('Operasional Kolam'!F2:F${meta.lastOpsRow})` }
            : 0,
        numFmt: WEIGHT_FORMAT,
      },
      {
        category: 'Operasional Kolam',
        metric: 'Total Mortalitas (ekor)',
        value:
          meta.opsCount > 0
            ? { formula: `SUM('Operasional Kolam'!G2:G${meta.lastOpsRow})` }
            : 0,
        numFmt: INT_FORMAT,
      },
    ];

    const startRow = header.number + 1;
    rows.forEach((item) => {
      const row = sheet.addRow([item.category, item.metric, item.value]);
      row.getCell(1).fill = SUBHEADER_FILL;
      row.getCell(1).font = { bold: true };
      row.getCell(3).numFmt = item.numFmt;
      row.getCell(3).font = { bold: true };
    });
    this.applyBorders(sheet, startRow, startRow + rows.length - 1, 3);
    this.autoFitColumns(sheet);
  }
}
