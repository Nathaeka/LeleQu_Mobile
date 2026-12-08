import React, { useMemo, useState } from 'react';
import {
  CheckCircle2,
  MapPin,
  Phone,
  Plus,
  Search,
  ShoppingBag,
} from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import { HARVEST_CATFISH_IMAGE } from '../../data/mockData';
import { CustomerOrder, OrderStatus } from '../../types/lelequ';
import {
  canManageOrders,
  formatDateTimeID,
  formatIDR,
  formatNumber,
} from '../../utils/rbac';
import { EmptyState } from '../ui/EmptyState';
import { ModalDrawer } from '../ui/ModalDrawer';
import { OrderStatusLabel } from '../ui/StatusText';

export function OrdersScreen() {
  const { currentUser, orders, ponds, createOrder, updateOrderStatus } = useLeleQu();
  const [statusFilter, setStatusFilter] = useState<'Semua' | OrderStatus>('Semua');
  const [searchQuery, setSearchQuery] = useState('');
  const [detailOrderId, setDetailOrderId] = useState<string | null>(null);
  const [createOpen, setCreateOpen] = useState(false);
  const [imgFailed, setImgFailed] = useState(false);
  const [formError, setFormError] = useState<string | null>(null);

  // Create order form
  const [customerName, setCustomerName] = useState('');
  const [customerPhone, setCustomerPhone] = useState('');
  const [customerAddress, setCustomerAddress] = useState('');
  const [pondId, setPondId] = useState(ponds[0]?.id ?? '');
  const [sizeGrade, setSizeGrade] = useState('Isi 8–9 ekor/kg');
  const [weightKg, setWeightKg] = useState('100');
  const [pricePerKg, setPricePerKg] = useState('23000');
  const [deliveryDate, setDeliveryDate] = useState('2026-11-17T08:00');
  const [paymentMethod, setPaymentMethod] =
    useState<CustomerOrder['paymentMethod']>('Transfer Bank');
  const [notes, setNotes] = useState('');

  if (!currentUser || !canManageOrders(currentUser.role)) {
    return (
      <EmptyState
        title="Akses Dibatasi"
        description="Halaman manajemen pesanan pelanggan hanya tersedia untuk Admin / Manager."
      />
    );
  }

  const filteredOrders = useMemo(() => {
    return orders.filter((o) => {
      const matchStatus = statusFilter === 'Semua' || o.status === statusFilter;
      const q = searchQuery.trim().toLowerCase();
      const matchSearch =
        !q ||
        o.customerName.toLowerCase().includes(q) ||
        o.orderNumber.toLowerCase().includes(q) ||
        o.pondName.toLowerCase().includes(q);
      return matchStatus && matchSearch;
    });
  }, [orders, statusFilter, searchQuery]);

  const activeDetailOrder = detailOrderId
    ? orders.find((o) => o.id === detailOrderId) ?? null
    : null;

  const handleCreateOrder = (e: React.FormEvent) => {
    e.preventDefault();
    setFormError(null);
    if (!customerName.trim() || !customerPhone.trim()) {
      setFormError('Nama dan nomor telepon pelanggan wajib diisi.');
      return;
    }
    const res = createOrder({
      customerName,
      customerPhone,
      customerAddress,
      pondId,
      sizeGrade,
      weightKg: Number(weightKg),
      pricePerKg: Number(pricePerKg),
      deliveryDate,
      paymentMethod,
      notes,
    });
    if (!res.success && res.error) {
      setFormError(res.error);
      return;
    }
    setCreateOpen(false);
    setCustomerName('');
    setCustomerPhone('');
    setCustomerAddress('');
    setNotes('');
  };

  return (
    <div className="space-y-5">
      {/* Search, Filter & Create Button */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-3">
        <div className="relative flex-1 max-w-md">
          <Search
            className="w-4 h-4 text-[#5E7B6A] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none"
            aria-hidden="true"
          />
          <input
            type="search"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Cari pelanggan atau nomor pesanan..."
            className="w-full min-h-[44px] pl-10 pr-4 py-2 rounded-xl border border-[#DCE8E0] bg-white text-sm"
          />
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <div className="flex items-center gap-1 p-1 rounded-xl bg-[#E7F2EB] overflow-x-auto">
            {(['Semua', 'Menunggu', 'Diproses', 'Siap Kirim', 'Selesai', 'Dibatalkan'] as const).map(
              (st) => (
                <button
                  key={st}
                  type="button"
                  onClick={() => setStatusFilter(st)}
                  className={`min-h-[36px] px-3 py-1.5 rounded-lg text-xs font-medium transition-colors whitespace-nowrap shrink-0 cursor-pointer ${
                    statusFilter === st
                      ? 'bg-white text-[#134E35] shadow-xs font-semibold'
                      : 'text-[#4D6959]'
                  }`}
                >
                  {st}
                </button>
              )
            )}
          </div>

          <button
            type="button"
            onClick={() => {
              setFormError(null);
              setPondId(ponds[0]?.id ?? '');
              setCreateOpen(true);
            }}
            className="min-h-[44px] px-4 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold inline-flex items-center gap-1.5 cursor-pointer whitespace-nowrap"
          >
            <Plus className="w-4 h-4" aria-hidden="true" />
            Buat Pesanan
          </button>
        </div>
      </div>

      {/* Orders List */}
      {filteredOrders.length === 0 ? (
        <EmptyState
          title="Belum Ada Pesanan"
          description="Belum ada pesanan pelanggan pada status filter yang dipilih."
          actionLabel="Buat Pesanan Baru"
          onAction={() => setCreateOpen(true)}
        />
      ) : (
        <div className="bg-white border border-[#DCE8E0] rounded-2xl divide-y divide-[#E9F2EC]">
          {filteredOrders.map((order) => (
            <button
              key={order.id}
              type="button"
              onClick={() => setDetailOrderId(order.id)}
              className="w-full text-left p-4 sm:p-5 hover:bg-[#F9FCFA] transition-colors flex flex-col sm:flex-row sm:items-center justify-between gap-3 cursor-pointer"
            >
              <div className="min-w-0 space-y-1">
                <div className="flex flex-wrap items-center gap-2.5">
                  <span className="text-sm sm:text-base font-bold text-[#11241A]">
                    {order.customerName}
                  </span>
                  <OrderStatusLabel status={order.status} />
                </div>
                <p className="text-xs text-[#546E5F]">
                  {order.orderNumber} · {order.pondName} · {order.sizeGrade}
                </p>
                <p className="text-xs text-[#6B8576]">
                  Jadwal kirim: {formatDateTimeID(order.deliveryDate)} · {order.paymentMethod}
                </p>
              </div>

              <div className="sm:text-right shrink-0">
                <p className="text-base font-bold text-[#134E35] font-mono tabular-nums">
                  {formatIDR(order.totalAmount)}
                </p>
                <p className="text-xs text-[#546E5F] font-mono tabular-nums">
                  {formatNumber(order.weightKg)} kg × {formatIDR(order.pricePerKg)}
                </p>
              </div>
            </button>
          ))}
        </div>
      )}

      {/* Detail Pesanan Drawer / Modal */}
      <ModalDrawer
        open={Boolean(activeDetailOrder)}
        onClose={() => setDetailOrderId(null)}
        title={`Detail Pesanan ${activeDetailOrder?.orderNumber ?? ''}`}
        subtitle={activeDetailOrder?.customerName}
        maxWidthClass="sm:max-w-xl"
      >
        {activeDetailOrder && (
          <div className="space-y-5">
            <div className="flex items-center justify-between gap-3">
              <OrderStatusLabel status={activeDetailOrder.status} />
              <span className="text-xs text-[#546E5F] font-mono tabular-nums">
                Dipesan {formatDateTimeID(activeDetailOrder.orderDate)}
              </span>
            </div>

            {/* Harvest Grade Reference Card */}
            <div className="flex items-center gap-4 p-3.5 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
              {!imgFailed ? (
                <img
                  src={HARVEST_CATFISH_IMAGE}
                  alt="Lele konsumsi siap sortir"
                  referrerPolicy="no-referrer"
                  onError={() => setImgFailed(true)}
                  className="w-20 h-16 rounded-lg object-cover shrink-0"
                />
              ) : (
                <div className="w-20 h-16 rounded-lg bg-[#D5ECDF] flex items-center justify-center shrink-0">
                  <ShoppingBag className="w-6 h-6 text-[#134E35]" />
                </div>
              )}
              <div className="min-w-0">
                <p className="text-sm font-bold text-[#11241A]">
                  {activeDetailOrder.pondName}
                </p>
                <p className="text-xs text-[#546E5F] mt-0.5">
                  Grade: {activeDetailOrder.sizeGrade}
                </p>
                <p className="text-sm font-bold text-[#134E35] mt-1 font-mono tabular-nums">
                  {activeDetailOrder.weightKg} kg · {formatIDR(activeDetailOrder.totalAmount)}
                </p>
              </div>
            </div>

            {/* Customer Details */}
            <div className="space-y-2 text-sm border-t border-b border-[#E9F2EC] py-3.5">
              <div className="flex items-start gap-2.5 text-[#11241A]">
                <Phone className="w-4 h-4 text-[#546E5F] shrink-0 mt-0.5" aria-hidden="true" />
                <span className="font-mono tabular-nums">{activeDetailOrder.customerPhone}</span>
              </div>
              <div className="flex items-start gap-2.5 text-[#11241A]">
                <MapPin className="w-4 h-4 text-[#546E5F] shrink-0 mt-0.5" aria-hidden="true" />
                <span>{activeDetailOrder.customerAddress || 'Ambil di tambak'}</span>
              </div>
              <p className="text-xs text-[#546E5F] pt-1">
                Metode bayar: <span className="font-medium text-[#11241A]">{activeDetailOrder.paymentMethod}</span> · Jadwal kirim: <span className="font-medium text-[#11241A]">{formatDateTimeID(activeDetailOrder.deliveryDate)}</span>
              </p>
              {activeDetailOrder.notes && (
                <p className="text-xs text-[#546E5F] bg-[#F8FBF9] p-2.5 rounded-lg border border-[#E6F0EA]">
                  Catatan: {activeDetailOrder.notes}
                </p>
              )}
            </div>

            {/* Status Workflow Actions */}
            {activeDetailOrder.status !== 'Selesai' &&
              activeDetailOrder.status !== 'Dibatalkan' && (
                <div className="space-y-2.5">
                  <p className="text-xs font-semibold text-[#11241A]">
                    Perbarui Status Pesanan
                  </p>
                  <div className="flex flex-wrap items-center gap-2">
                    {activeDetailOrder.status === 'Menunggu' && (
                      <button
                        type="button"
                        onClick={() => updateOrderStatus(activeDetailOrder.id, 'Diproses')}
                        className="min-h-[44px] px-4 py-2 rounded-xl bg-[#134E35] text-white text-xs font-semibold hover:bg-[#1B6847] cursor-pointer"
                      >
                        Proses Pesanan
                      </button>
                    )}
                    {activeDetailOrder.status === 'Diproses' && (
                      <button
                        type="button"
                        onClick={() => updateOrderStatus(activeDetailOrder.id, 'Siap Kirim')}
                        className="min-h-[44px] px-4 py-2 rounded-xl bg-[#134E35] text-white text-xs font-semibold hover:bg-[#1B6847] cursor-pointer"
                      >
                        Tandai Siap Kirim
                      </button>
                    )}
                    <button
                      type="button"
                      onClick={() => updateOrderStatus(activeDetailOrder.id, 'Selesai')}
                      className="min-h-[44px] px-4 py-2 rounded-xl bg-[#15803D] text-white text-xs font-semibold hover:bg-[#166534] inline-flex items-center gap-1.5 cursor-pointer"
                    >
                      <CheckCircle2 className="w-4 h-4" aria-hidden="true" />
                      Selesaikan &amp; Catat Pendapatan
                    </button>
                    <button
                      type="button"
                      onClick={() => updateOrderStatus(activeDetailOrder.id, 'Dibatalkan')}
                      className="min-h-[44px] px-4 py-2 rounded-xl border border-[#FECACA] text-[#B91C1C] text-xs font-semibold hover:bg-[#FEE2E2] cursor-pointer"
                    >
                      Batalkan
                    </button>
                  </div>
                </div>
              )}
          </div>
        )}
      </ModalDrawer>

      {/* Create New Order Modal */}
      <ModalDrawer
        open={createOpen}
        onClose={() => setCreateOpen(false)}
        title="Buat Pesanan Pelanggan"
        subtitle="Catat pesanan panen lele konsumsi baru"
      >
        <form onSubmit={handleCreateOrder} className="space-y-4">
          {formError && (
            <div className="p-3 rounded-xl bg-[#FEE2E2] text-xs text-[#991B1B]">
              {formError}
            </div>
          )}

          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Nama Pelanggan / Warung / Mitra
            </label>
            <input
              type="text"
              required
              value={customerName}
              onChange={(e) => setCustomerName(e.target.value)}
              placeholder="Contoh: RM Pecel Lele Jaya"
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
            />
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                No. Telepon / WhatsApp
              </label>
              <input
                type="text"
                required
                value={customerPhone}
                onChange={(e) => setCustomerPhone(e.target.value)}
                placeholder="0812-xxxx-xxxx"
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Metode Pembayaran
              </label>
              <select
                value={paymentMethod}
                onChange={(e) =>
                  setPaymentMethod(e.target.value as CustomerOrder['paymentMethod'])
                }
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
              >
                <option value="Transfer Bank">Transfer Bank</option>
                <option value="Tunai">Tunai</option>
                <option value="QRIS">QRIS</option>
              </select>
            </div>
          </div>

          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Alamat Pengiriman
            </label>
            <input
              type="text"
              value={customerAddress}
              onChange={(e) => setCustomerAddress(e.target.value)}
              placeholder="Alamat tujuan pengiriman"
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
            />
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Sumber Kolam
              </label>
              <select
                value={pondId}
                onChange={(e) => setPondId(e.target.value)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
              >
                {ponds.map((p) => (
                  <option key={p.id} value={p.id}>
                    {p.name} ({p.fishStage})
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Ukuran / Grade
              </label>
              <input
                type="text"
                required
                value={sizeGrade}
                onChange={(e) => setSizeGrade(e.target.value)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
              />
            </div>
          </div>

          <div className="grid grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Berat Pesanan (kg)
              </label>
              <input
                type="number"
                min={1}
                required
                value={weightKg}
                onChange={(e) => setWeightKg(e.target.value)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Harga per kg (Rp)
              </label>
              <input
                type="number"
                min={1000}
                step={500}
                required
                value={pricePerKg}
                onChange={(e) => setPricePerKg(e.target.value)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
              />
            </div>
          </div>

          <div className="p-3 rounded-xl bg-[#EDF6F0] flex items-center justify-between text-sm">
            <span className="text-[#546E5F]">Estimasi Total Tagihan</span>
            <span className="font-bold text-[#134E35] font-mono tabular-nums">
              {formatIDR((Number(weightKg) || 0) * (Number(pricePerKg) || 0))}
            </span>
          </div>

          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Jadwal Pengiriman
            </label>
            <input
              type="datetime-local"
              value={deliveryDate}
              onChange={(e) => setDeliveryDate(e.target.value)}
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono"
            />
          </div>

          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Catatan Pesanan
            </label>
            <input
              type="text"
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              placeholder="Contoh: Kirim kondisi hidup dengan aerator"
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
            />
          </div>

          <div className="flex items-center justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={() => setCreateOpen(false)}
              className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F]"
            >
              Batal
            </button>
            <button
              type="submit"
              className="min-h-[44px] px-5 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold cursor-pointer"
            >
              Simpan Pesanan
            </button>
          </div>
        </form>
      </ModalDrawer>
    </div>
  );
}
