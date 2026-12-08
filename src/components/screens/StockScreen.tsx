import React, { useEffect, useMemo, useRef, useState } from 'react';
import {
  ArrowDownLeft,
  ArrowUpRight,
  ChevronLeft,
  ChevronRight,
  Minus,
  Plus,
  Search,
} from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import { StockCategory, StockReason } from '../../types/lelequ';
import {
  formatDateTimeID,
  formatNumber,
  getVisiblePonds,
} from '../../utils/rbac';
import { EmptyState } from '../ui/EmptyState';
import { ModalDrawer } from '../ui/ModalDrawer';

export function StockScreen() {
  const {
    currentUser,
    ponds,
    stockBatches,
    stockMovements,
    recordStockIn,
    recordStockOut,
  } = useLeleQu();

  const [activeTab, setActiveTab] = useState<'batches' | 'movements'>('batches');
  const [categoryFilter, setCategoryFilter] = useState<'Semua' | StockCategory>('Semua');
  const [searchQuery, setSearchQuery] = useState('');

  // Modal state for Tambah Stok / Catat Stok Keluar
  const [stockModalMode, setStockModalMode] = useState<'MASUK' | 'KELUAR' | null>(null);
  const [selectedPondId, setSelectedPondId] = useState('');
  const [category, setCategory] = useState<StockCategory>('Konsumsi');
  const [sizeGrade, setSizeGrade] = useState('Isi 8–9 ekor/kg');
  const [reason, setReason] = useState<StockReason>('Panen Masuk');
  const [quantityEkor, setQuantityEkor] = useState('500');
  const [weightKg, setWeightKg] = useState('55');
  const [note, setNote] = useState('');
  const [formError, setFormError] = useState<string | null>(null);

  const tableScrollRef = useRef<HTMLDivElement | null>(null);
  const [scrollLeftPos, setScrollLeftPos] = useState(0);
  const [maxScrollLeft, setMaxScrollLeft] = useState(0);

  if (!currentUser) return null;

  const visiblePonds = getVisiblePonds(currentUser, ponds);
  const visiblePondIds = new Set(visiblePonds.map((p) => p.id));

  const visibleBatches = useMemo(() => {
    return stockBatches.filter((b) => {
      if (!visiblePondIds.has(b.pondId)) return false;
      const matchCat = categoryFilter === 'Semua' || b.category === categoryFilter;
      const q = searchQuery.trim().toLowerCase();
      const matchSearch =
        !q ||
        b.pondName.toLowerCase().includes(q) ||
        b.sizeGrade.toLowerCase().includes(q);
      return matchCat && matchSearch;
    });
  }, [stockBatches, visiblePondIds, categoryFilter, searchQuery]);

  useEffect(() => {
    const el = tableScrollRef.current;
    if (!el || activeTab !== 'batches') {
      setMaxScrollLeft(0);
      setScrollLeftPos(0);
      return;
    }

    const syncMetrics = () => {
      const nextMax = Math.max(0, el.scrollWidth - el.clientWidth);
      setMaxScrollLeft(nextMax);
      setScrollLeftPos(Math.min(el.scrollLeft, nextMax));
    };

    syncMetrics();
    const observer =
      typeof ResizeObserver !== 'undefined' ? new ResizeObserver(syncMetrics) : null;
    observer?.observe(el);
    window.addEventListener('resize', syncMetrics);

    return () => {
      observer?.disconnect();
      window.removeEventListener('resize', syncMetrics);
    };
  }, [activeTab, visibleBatches.length]);

  const handleTableScroll = () => {
    const el = tableScrollRef.current;
    if (!el) return;
    setScrollLeftPos(el.scrollLeft);
  };

  const handleSliderChange = (nextLeft: number) => {
    const el = tableScrollRef.current;
    if (!el) return;
    el.scrollLeft = nextLeft;
    setScrollLeftPos(nextLeft);
  };

  const visibleMovements = useMemo(() => {
    return stockMovements.filter((m) => {
      if (!visiblePondIds.has(m.pondId)) return false;
      const q = searchQuery.trim().toLowerCase();
      return (
        !q ||
        m.pondName.toLowerCase().includes(q) ||
        m.reason.toLowerCase().includes(q) ||
        m.note.toLowerCase().includes(q)
      );
    });
  }, [stockMovements, visiblePondIds, searchQuery]);

  const totalBibitEkor = stockBatches
    .filter((b) => visiblePondIds.has(b.pondId) && b.category === 'Bibit')
    .reduce((sum, b) => sum + b.quantityEkor, 0);
  const totalKonsumsiEkor = stockBatches
    .filter((b) => visiblePondIds.has(b.pondId) && b.category === 'Konsumsi')
    .reduce((sum, b) => sum + b.quantityEkor, 0);
  const totalKonsumsiKg = stockBatches
    .filter((b) => visiblePondIds.has(b.pondId) && b.category === 'Konsumsi')
    .reduce((sum, b) => sum + b.weightKg, 0);

  const totalMasukEkor = visibleMovements
    .filter((m) => m.direction === 'MASUK')
    .reduce((sum, m) => sum + m.quantityEkor, 0);
  const totalKeluarEkor = visibleMovements
    .filter((m) => m.direction === 'KELUAR')
    .reduce((sum, m) => sum + m.quantityEkor, 0);

  const openStockModal = (mode: 'MASUK' | 'KELUAR', defaultPondId?: string) => {
    setFormError(null);
    const firstPond = defaultPondId || visiblePonds[0]?.id || '';
    setSelectedPondId(firstPond);
    setStockModalMode(mode);
    if (mode === 'MASUK') {
      setReason('Tebar Bibit');
      setCategory('Bibit');
      setSizeGrade('Bibit 7–9 cm');
      setQuantityEkor('1000');
      setWeightKg('18');
    } else {
      setReason('Penjualan');
      setCategory('Konsumsi');
      setSizeGrade('Isi 8–9 ekor/kg');
      setQuantityEkor('400');
      setWeightKg('45');
    }
    setNote('');
  };

  const handleSubmitStock = (e: React.FormEvent) => {
    e.preventDefault();
    if (!stockModalMode) return;
    setFormError(null);

    const payload = {
      pondId: selectedPondId,
      category,
      sizeGrade,
      reason,
      quantityEkor: Number(quantityEkor),
      weightKg: Number(weightKg),
      note,
    };

    const res =
      stockModalMode === 'MASUK' ? recordStockIn(payload) : recordStockOut(payload);

    if (!res.success && res.error) {
      setFormError(res.error);
      return;
    }
    setStockModalMode(null);
  };

  return (
    <div className="space-y-6">
      {/* Stock Summary KPIs */}
      <section className="grid grid-cols-2 lg:grid-cols-4 gap-3.5 sm:gap-4">
        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
          <p className="text-xs font-medium text-[#546E5F]">Stok Lele Konsumsi</p>
          <p className="text-xl sm:text-2xl font-bold text-[#11241A] mt-1.5 font-mono tabular-nums">
            {formatNumber(Math.round(totalKonsumsiKg))} kg
          </p>
          <p className="text-xs text-[#546E5F] mt-0.5 font-mono tabular-nums">
            {formatNumber(totalKonsumsiEkor)} ekor
          </p>
        </div>
        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
          <p className="text-xs font-medium text-[#546E5F]">Stok Bibit Aktif</p>
          <p className="text-xl sm:text-2xl font-bold text-[#11241A] mt-1.5 font-mono tabular-nums">
            {formatNumber(totalBibitEkor)} ekor
          </p>
          <p className="text-xs text-[#546E5F] mt-0.5">Siap dibesarkan</p>
        </div>
        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
          <p className="text-xs font-medium text-[#546E5F]">Total Mutasi Masuk</p>
          <p className="text-xl sm:text-2xl font-bold text-[#15803D] mt-1.5 font-mono tabular-nums">
            +{formatNumber(totalMasukEkor)}
          </p>
          <p className="text-xs text-[#546E5F] mt-0.5">ekor tercatat</p>
        </div>
        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
          <p className="text-xs font-medium text-[#546E5F]">Total Mutasi Keluar</p>
          <p className="text-xl sm:text-2xl font-bold text-[#B45309] mt-1.5 font-mono tabular-nums">
            -{formatNumber(totalKeluarEkor)}
          </p>
          <p className="text-xs text-[#546E5F] mt-0.5">panen &amp; mortalitas</p>
        </div>
      </section>

      {/* Action Buttons & Segmented Tabs */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-2">
          <div className="flex items-center gap-1 p-1 rounded-xl bg-[#E7F2EB]">
            <button
              type="button"
              onClick={() => setActiveTab('batches')}
              className={`min-h-[38px] px-4 py-1.5 rounded-lg text-xs font-semibold transition-colors cursor-pointer whitespace-nowrap ${
                activeTab === 'batches'
                  ? 'bg-white text-[#134E35] shadow-xs'
                  : 'text-[#4D6959] hover:text-[#11241A]'
              }`}
            >
              Daftar Batch Stok
            </button>
            <button
              type="button"
              onClick={() => setActiveTab('movements')}
              className={`min-h-[38px] px-4 py-1.5 rounded-lg text-xs font-semibold transition-colors cursor-pointer whitespace-nowrap ${
                activeTab === 'movements'
                  ? 'bg-white text-[#134E35] shadow-xs'
                  : 'text-[#4D6959] hover:text-[#11241A]'
              }`}
            >
              Riwayat Mutasi ({visibleMovements.length})
            </button>
          </div>

          <div className="relative flex-1 min-w-[200px]">
            <Search
              className="w-4 h-4 text-[#5E7B6A] absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none"
              aria-hidden="true"
            />
            <input
              type="search"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder="Cari kolam atau ukuran..."
              className="w-full min-h-[42px] pl-9 pr-3 py-2 rounded-xl border border-[#DCE8E0] bg-white text-sm"
            />
          </div>
        </div>

        <div className="flex items-center gap-2.5">
          <button
            type="button"
            onClick={() => openStockModal('MASUK')}
            className="min-h-[44px] px-4 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold inline-flex items-center gap-1.5 cursor-pointer whitespace-nowrap"
          >
            <Plus className="w-4 h-4" aria-hidden="true" />
            Tambah Stok
          </button>
          <button
            type="button"
            onClick={() => openStockModal('KELUAR')}
            className="min-h-[44px] px-4 py-2 rounded-xl border border-[#CBE0D3] bg-white hover:bg-[#EDF6F0] text-[#134E35] text-sm font-semibold inline-flex items-center gap-1.5 cursor-pointer whitespace-nowrap"
          >
            <Minus className="w-4 h-4" aria-hidden="true" />
            Catat Stok Keluar
          </button>
        </div>
      </div>

      {/* Category Filter for Batches */}
      {activeTab === 'batches' && (
        <div className="flex items-center gap-1 p-1 rounded-xl bg-[#E7F2EB] w-fit">
          {(['Semua', 'Konsumsi', 'Bibit'] as const).map((cat) => (
            <button
              key={cat}
              type="button"
              onClick={() => setCategoryFilter(cat)}
              className={`min-h-[34px] px-3 py-1 rounded-lg text-xs font-medium transition-colors cursor-pointer whitespace-nowrap ${
                categoryFilter === cat
                  ? 'bg-white text-[#134E35] shadow-xs font-semibold'
                  : 'text-[#4D6959]'
              }`}
            >
              {cat}
            </button>
          ))}
        </div>
      )}

      {/* Tab Content */}
      {activeTab === 'batches' ? (
        visibleBatches.length === 0 ? (
          <EmptyState
            title="Stok Ikan Belum Tersedia"
            description="Catat penambahan stok bibit atau hasil sortir panen masuk ke kolam."
            actionLabel="Tambah Stok"
            onAction={() => openStockModal('MASUK')}
          />
        ) : (
          <div className="bg-white border border-[#DCE8E0] rounded-2xl overflow-hidden">
            <div
              ref={tableScrollRef}
              onScroll={handleTableScroll}
              className="overflow-x-auto"
            >
              <table className="w-full min-w-[660px] text-left border-collapse">
                <thead>
                  <tr className="border-b border-[#E6F0EA] bg-[#F8FBF9] text-xs font-semibold text-[#546E5F]">
                    <th className="py-3.5 px-4 whitespace-nowrap">Kolam &amp; Kategori</th>
                    <th className="py-3.5 px-4 whitespace-nowrap">Ukuran / Grade</th>
                    <th className="py-3.5 px-4 text-right whitespace-nowrap">Jumlah (Ekor)</th>
                    <th className="py-3.5 px-4 text-right whitespace-nowrap">Estimasi Berat</th>
                    <th className="py-3.5 px-4 text-right whitespace-nowrap">Aksi Cepat</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-[#EEF5F0] text-sm">
                  {visibleBatches.map((batch) => (
                    <tr key={batch.id} className="hover:bg-[#F9FCFA]">
                      <td className="py-3.5 px-4 whitespace-nowrap">
                        <p className="font-semibold text-[#11241A]">{batch.pondName}</p>
                        <p className="text-xs text-[#546E5F]">
                          {batch.category} · Diperbarui {formatDateTimeID(batch.updatedAt)}
                        </p>
                      </td>
                      <td className="py-3.5 px-4 text-[#2A4938] whitespace-nowrap">
                        {batch.sizeGrade}
                      </td>
                      <td className="py-3.5 px-4 text-right font-mono tabular-nums font-semibold text-[#11241A] whitespace-nowrap">
                        {formatNumber(batch.quantityEkor)}
                      </td>
                      <td className="py-3.5 px-4 text-right font-mono tabular-nums font-semibold text-[#134E35] whitespace-nowrap">
                        {formatNumber(batch.weightKg)} kg
                      </td>
                      <td className="py-3.5 px-4 text-right whitespace-nowrap">
                        <div className="inline-flex items-center gap-1.5">
                          <button
                            type="button"
                            onClick={() => openStockModal('MASUK', batch.pondId)}
                            className="min-h-[36px] px-2.5 py-1 rounded-lg bg-[#E9F5EE] text-[#134E35] text-xs font-semibold hover:bg-[#D5ECDF] cursor-pointer whitespace-nowrap"
                          >
                            + Masuk
                          </button>
                          <button
                            type="button"
                            onClick={() => openStockModal('KELUAR', batch.pondId)}
                            className="min-h-[36px] px-2.5 py-1 rounded-lg border border-[#DCE8E0] text-[#546E5F] text-xs font-semibold hover:bg-[#F6FAF7] cursor-pointer whitespace-nowrap"
                          >
                            - Keluar
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            {maxScrollLeft > 2 && (
              <div className="border-t border-[#E6F0EA] bg-[#F8FBF9] px-3 py-2.5 flex items-center gap-2.5">
                <button
                  type="button"
                  aria-label="Geser tabel ke kiri"
                  onClick={() => handleSliderChange(Math.max(0, scrollLeftPos - 140))}
                  disabled={scrollLeftPos <= 0}
                  className="w-8 h-8 rounded-lg border border-[#DCE8E0] bg-white text-[#134E35] flex items-center justify-center disabled:opacity-40 cursor-pointer shrink-0"
                >
                  <ChevronLeft className="w-4 h-4" aria-hidden="true" />
                </button>
                <input
                  type="range"
                  min={0}
                  max={Math.round(maxScrollLeft)}
                  value={Math.min(Math.round(scrollLeftPos), Math.round(maxScrollLeft))}
                  onChange={(e) => handleSliderChange(Number(e.target.value))}
                  aria-label="Alat geser horizontal tabel stok"
                  className="flex-1 h-2 bg-[#DCE8E0] rounded-lg accent-[#134E35] cursor-pointer"
                />
                <button
                  type="button"
                  aria-label="Geser tabel ke kanan"
                  onClick={() =>
                    handleSliderChange(Math.min(maxScrollLeft, scrollLeftPos + 140))
                  }
                  disabled={scrollLeftPos >= maxScrollLeft - 1}
                  className="w-8 h-8 rounded-lg border border-[#DCE8E0] bg-white text-[#134E35] flex items-center justify-center disabled:opacity-40 cursor-pointer shrink-0"
                >
                  <ChevronRight className="w-4 h-4" aria-hidden="true" />
                </button>
              </div>
            )}
          </div>
        )
      ) : visibleMovements.length === 0 ? (
        <EmptyState
          title="Belum Ada Riwayat Mutasi Stok"
          description="Mutasi stok masuk dan keluar akan tercatat otomatis di sini."
        />
      ) : (
        <div className="bg-white border border-[#DCE8E0] rounded-2xl divide-y divide-[#E9F2EC]">
          {visibleMovements.map((mov) => {
            const isMasuk = mov.direction === 'MASUK';
            return (
              <div
                key={mov.id}
                className="p-4 sm:p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-3"
              >
                <div className="flex items-start gap-3">
                  <div
                    className={`w-10 h-10 rounded-xl flex items-center justify-center shrink-0 ${
                      isMasuk
                        ? 'bg-[#DCFCE7] text-[#15803D]'
                        : 'bg-[#FEF3C7] text-[#B45309]'
                    }`}
                  >
                    {isMasuk ? (
                      <ArrowDownLeft className="w-5 h-5" aria-hidden="true" />
                    ) : (
                      <ArrowUpRight className="w-5 h-5" aria-hidden="true" />
                    )}
                  </div>
                  <div>
                    <p className="text-sm font-bold text-[#11241A]">
                      {mov.reason} · {mov.pondName}
                    </p>
                    <p className="text-xs text-[#546E5F] mt-0.5">{mov.note}</p>
                    <p className="text-[11px] text-[#6B8576] mt-1">
                      Dicatat oleh {mov.recordedBy} · {formatDateTimeID(mov.recordedAt)}
                    </p>
                  </div>
                </div>

                <div className="sm:text-right pl-13 sm:pl-0 shrink-0">
                  <p
                    className={`text-sm font-bold font-mono tabular-nums ${
                      isMasuk ? 'text-[#15803D]' : 'text-[#B45309]'
                    }`}
                  >
                    {isMasuk ? '+' : '-'}
                    {formatNumber(mov.quantityEkor)} ekor
                  </p>
                  <p className="text-xs text-[#546E5F] font-mono tabular-nums">
                    {mov.weightKg} kg
                  </p>
                </div>
              </div>
            );
          })}
        </div>
      )}

      {/* Stock In / Out Form Modal */}
      <ModalDrawer
        open={Boolean(stockModalMode)}
        onClose={() => setStockModalMode(null)}
        title={stockModalMode === 'MASUK' ? 'Tambah Stok Masuk' : 'Catat Stok Keluar'}
        subtitle={
          stockModalMode === 'MASUK'
            ? 'Catat tebar bibit baru atau hasil sortir panen masuk ke kolam'
            : 'Catat penjualan langsung, sortir keluar, atau mortalitas ikan'
        }
      >
        <form onSubmit={handleSubmitStock} className="space-y-4">
          {formError && (
            <div className="p-3 rounded-xl bg-[#FEE2E2] text-xs text-[#991B1B]">
              {formError}
            </div>
          )}

          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Pilih Kolam
            </label>
            <select
              value={selectedPondId}
              onChange={(e) => setSelectedPondId(e.target.value)}
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
            >
              {visiblePonds.map((p) => (
                <option key={p.id} value={p.id}>
                  {p.name} ({formatNumber(p.population)} ekor)
                </option>
              ))}
            </select>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Jenis Mutasi
              </label>
              <select
                value={reason}
                onChange={(e) => setReason(e.target.value as StockReason)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
              >
                {stockModalMode === 'MASUK' ? (
                  <>
                    <option value="Tebar Bibit">Tebar Bibit</option>
                    <option value="Panen Masuk">Panen / Sortir Masuk</option>
                    <option value="Sortir Kolam">Pindahan Antar Kolam</option>
                  </>
                ) : (
                  <>
                    <option value="Penjualan">Panen / Penjualan</option>
                    <option value="Mortalitas">Mortalitas (Kematian)</option>
                    <option value="Sortir Kolam">Sortir Keluar</option>
                  </>
                )}
              </select>
            </div>

            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Kategori Ikan
              </label>
              <select
                value={category}
                onChange={(e) => setCategory(e.target.value as StockCategory)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
              >
                <option value="Konsumsi">Konsumsi</option>
                <option value="Bibit">Bibit</option>
                <option value="Indukan">Indukan</option>
              </select>
            </div>
          </div>

          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Ukuran / Grade Ikan
            </label>
            <input
              type="text"
              required
              value={sizeGrade}
              onChange={(e) => setSizeGrade(e.target.value)}
              placeholder="Contoh: Isi 8–9 ekor/kg atau Bibit 7–9 cm"
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
            />
          </div>

          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Jumlah (ekor)
              </label>
              <input
                type="number"
                min={1}
                required
                value={quantityEkor}
                onChange={(e) => setQuantityEkor(e.target.value)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Total Berat (kg)
              </label>
              <input
                type="number"
                step="0.1"
                min={0.1}
                required
                value={weightKg}
                onChange={(e) => setWeightKg(e.target.value)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
              />
            </div>
          </div>

          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Keterangan Tambahan
            </label>
            <textarea
              rows={2}
              value={note}
              onChange={(e) => setNote(e.target.value)}
              placeholder="Catatan sumber bibit, tujuan pengiriman, atau keterangan lainnya"
              className="w-full px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
            />
          </div>

          <div className="flex items-center justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={() => setStockModalMode(null)}
              className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F]"
            >
              Batal
            </button>
            <button
              type="submit"
              className="min-h-[44px] px-5 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold cursor-pointer"
            >
              {stockModalMode === 'MASUK' ? 'Simpan Stok Masuk' : 'Simpan Stok Keluar'}
            </button>
          </div>
        </form>
      </ModalDrawer>
    </div>
  );
}
