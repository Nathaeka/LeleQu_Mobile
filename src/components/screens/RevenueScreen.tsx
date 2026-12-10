import { useMemo, useState } from 'react';
import { Download, Search } from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import { HISTORICAL_MONTHLY_REVENUE } from '../../data/mockData';
import {
  canViewRevenue,
  formatDateTimeID,
  formatIDR,
  formatNumber,
} from '../../utils/rbac';
import { EmptyState } from '../ui/EmptyState';

export function RevenueScreen() {
  const { currentUser, revenueEntries } = useLeleQu();
  const [searchQuery, setSearchQuery] = useState('');
  const [methodFilter, setMethodFilter] = useState<'Semua' | 'Transfer Bank' | 'Tunai' | 'QRIS'>(
    'Semua'
  );

  if (!currentUser || !canViewRevenue(currentUser.role)) {
    return (
      <EmptyState
        title="Akses Dibatasi"
        description="Laporan pendapatan dan keuangan hanya tersedia untuk Admin / Manager."
      />
    );
  }

  const currentMonthRevenue = revenueEntries.reduce((sum, r) => sum + r.amount, 0);
  const currentMonthKg = revenueEntries.reduce((sum, r) => sum + r.weightKg, 0);
  const avgOrderValue =
    revenueEntries.length > 0 ? Math.round(currentMonthRevenue / revenueEntries.length) : 0;

  const monthlySeries = useMemo(() => {
    return [
      ...HISTORICAL_MONTHLY_REVENUE,
      {
        monthLabel: 'Nov (Berjalan)',
        revenue: currentMonthRevenue,
        weightKg: currentMonthKg,
      },
    ];
  }, [currentMonthRevenue, currentMonthKg]);

  const maxMonthlyRevenue = Math.max(
    1,
    ...monthlySeries.map((item) => item.revenue)
  );

  const filteredEntries = useMemo(() => {
    return revenueEntries.filter((entry) => {
      const matchMethod =
        methodFilter === 'Semua' || entry.paymentMethod === methodFilter;
      const q = searchQuery.trim().toLowerCase();
      const matchSearch =
        !q ||
        entry.customerName.toLowerCase().includes(q) ||
        entry.orderNumber.toLowerCase().includes(q) ||
        entry.notes.toLowerCase().includes(q);
      return matchMethod && matchSearch;
    });
  }, [revenueEntries, methodFilter, searchQuery]);

  const handleExportCsv = () => {
    const headers = [
      'Tanggal',
      'No Pesanan',
      'Pelanggan',
      'Berat (kg)',
      'Nominal (IDR)',
      'Metode Pembayaran',
      'Keterangan',
    ];
    const rows = filteredEntries.map((r) => [
      r.date,
      r.orderNumber,
      `"${r.customerName.replace(/"/g, '""')}"`,
      String(r.weightKg),
      String(r.amount),
      r.paymentMethod,
      `"${r.notes.replace(/"/g, '""')}"`,
    ]);
    const csv = [headers.join(','), ...rows.map((row) => row.join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.href = url;
    link.setAttribute('download', 'laporan-pendapatan-lelequ.csv');
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
    URL.revokeObjectURL(url);
  };

  return (
    <div className="space-y-6">
      {/* Revenue KPI Strip */}
      <section className="grid grid-cols-2 lg:grid-cols-4 gap-3.5 sm:gap-4">
        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
          <p className="text-xs font-medium text-[#546E5F]">Pendapatan Bulan Ini</p>
          <p className="text-xl sm:text-2xl font-bold text-[#134E35] mt-1.5 font-mono tabular-nums">
            {formatIDR(currentMonthRevenue)}
          </p>
          <p className="text-xs text-[#546E5F] mt-0.5">November 2026</p>
        </div>

        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
          <p className="text-xs font-medium text-[#546E5F]">Volume Panen Terjual</p>
          <p className="text-xl sm:text-2xl font-bold text-[#11241A] mt-1.5 font-mono tabular-nums">
            {formatNumber(currentMonthKg)} kg
          </p>
          <p className="text-xs text-[#546E5F] mt-0.5">
            {revenueEntries.length} transaksi selesai
          </p>
        </div>

        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
          <p className="text-xs font-medium text-[#546E5F]">Rata-rata per Pesanan</p>
          <p className="text-xl sm:text-2xl font-bold text-[#11241A] mt-1.5 font-mono tabular-nums">
            {formatIDR(avgOrderValue)}
          </p>
          <p className="text-xs text-[#546E5F] mt-0.5">Nilai transaksi bersih</p>
        </div>

        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
          <p className="text-xs font-medium text-[#546E5F]">Harga Rata-rata / kg</p>
          <p className="text-xl sm:text-2xl font-bold text-[#11241A] mt-1.5 font-mono tabular-nums">
            {formatIDR(
              currentMonthKg > 0 ? Math.round(currentMonthRevenue / currentMonthKg) : 0
            )}
          </p>
          <p className="text-xs text-[#546E5F] mt-0.5">Lele konsumsi grade A</p>
        </div>
      </section>

      {/* 6-Month Revenue Bar Chart */}
      <section className="bg-white border border-[#DCE8E0] rounded-2xl p-5 sm:p-6">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 mb-5">
          <div>
            <h3 className="text-base sm:text-lg font-bold text-[#11241A]">
              Tren Pendapatan 6 Bulan Terakhir
            </h3>
            <p className="text-xs text-[#546E5F]">
              Perbandingan omzet bulanan penjualan panen ikan lele
            </p>
          </div>
          <button
            type="button"
            onClick={handleExportCsv}
            className="min-h-[42px] px-4 py-2 rounded-xl border border-[#CBE0D3] bg-[#F6FAF7] hover:bg-[#E4F2EA] text-xs font-semibold text-[#134E35] inline-flex items-center gap-2 cursor-pointer w-fit whitespace-nowrap"
          >
            <Download className="w-4 h-4" aria-hidden="true" />
            Ekspor CSV
          </button>
        </div>

        <div className="grid grid-cols-6 gap-2 sm:gap-4 items-end h-52 pt-4">
          {monthlySeries.map((item, idx) => {
            const heightPct = Math.max(
              10,
              Math.round((item.revenue / maxMonthlyRevenue) * 100)
            );
            const isCurrent = idx === monthlySeries.length - 1;
            return (
              <div
                key={item.monthLabel}
                className="flex flex-col items-center justify-end h-full gap-2"
              >
                <span className="text-[11px] font-mono tabular-nums text-[#546E5F] hidden sm:block">
                  {(item.revenue / 1000000).toFixed(1)} jt
                </span>
                <div className="w-full max-w-[54px] flex-1 flex items-end">
                  <div
                    className={`w-full rounded-t-xl transition-all ${
                      isCurrent ? 'bg-[#134E35]' : 'bg-[#94D3B2]'
                    }`}
                    style={{ height: `${heightPct}%` }}
                    title={`${item.monthLabel}: ${formatIDR(item.revenue)} (${item.weightKg} kg)`}
                  />
                </div>
                <span
                  className={`text-[11px] sm:text-xs text-center leading-tight ${
                    isCurrent ? 'font-bold text-[#134E35]' : 'font-medium text-[#546E5F]'
                  }`}
                >
                  {item.monthLabel}
                </span>
              </div>
            );
          })}
        </div>
      </section>

      {/* Transaction Ledger */}
      <section className="space-y-3">
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-3">
          <div className="relative flex-1 max-w-sm">
            <Search
              className="w-4 h-4 text-[#5E7B6A] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none"
              aria-hidden="true"
            />
            <input
              type="search"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Cari pelanggan atau nomor pesanan..."
              className="w-full min-h-[42px] pl-10 pr-4 py-2 rounded-xl border border-[#DCE8E0] bg-white text-sm"
            />
          </div>

          <div className="flex items-center gap-1 p-1 rounded-xl bg-[#E7F2EB] overflow-x-auto">
            {(['Semua', 'Transfer Bank', 'Tunai', 'QRIS'] as const).map((m) => (
              <button
                key={m}
                type="button"
                onClick={() => setMethodFilter(m)}
                className={`min-h-[36px] px-3 py-1 rounded-lg text-xs font-medium whitespace-nowrap cursor-pointer ${
                  methodFilter === m
                    ? 'bg-white text-[#134E35] shadow-xs font-semibold'
                    : 'text-[#4D6959]'
                }`}
              >
                {m}
              </button>
            ))}
          </div>
        </div>

        <div className="bg-white border border-[#DCE8E0] rounded-2xl overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="border-b border-[#E6F0EA] bg-[#F8FBF9] text-xs font-semibold text-[#546E5F]">
                  <th className="py-3.5 px-4">Pelanggan &amp; Referensi</th>
                  <th className="py-3.5 px-4">Metode</th>
                  <th className="py-3.5 px-4 text-right">Berat</th>
                  <th className="py-3.5 px-4 text-right">Nominal Masuk</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#EEF5F0] text-sm">
                {filteredEntries.map((entry) => (
                  <tr key={entry.id} className="hover:bg-[#F9FCFA]">
                    <td className="py-3.5 px-4">
                      <p className="font-semibold text-[#11241A]">{entry.customerName}</p>
                      <p className="text-xs text-[#546E5F]">
                        {entry.orderNumber} · {formatDateTimeID(entry.date)} · {entry.notes}
                      </p>
                    </td>
                    <td className="py-3.5 px-4 text-xs font-medium text-[#2A4938] whitespace-nowrap">
                      {entry.paymentMethod}
                    </td>
                    <td className="py-3.5 px-4 text-right font-mono tabular-nums text-[#11241A] whitespace-nowrap">
                      {entry.weightKg} kg
                    </td>
                    <td className="py-3.5 px-4 text-right font-mono tabular-nums font-bold text-[#134E35] whitespace-nowrap">
                      {formatIDR(entry.amount)}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </section>
    </div>
  );
}
