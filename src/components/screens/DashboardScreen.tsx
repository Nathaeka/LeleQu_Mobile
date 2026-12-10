import {
  ArrowRight,
  Boxes,
  CheckCircle2,
  Droplets,
  ShoppingBag,
  Wallet,
  Waves,
} from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import {
  canManageOrders,
  canViewRevenue,
  formatDateTimeID,
  formatIDR,
  formatNumber,
  getRoleDisplayName,
  getVisiblePonds,
} from '../../utils/rbac';
import { OrderStatusLabel, PondStatusLabel } from '../ui/StatusText';

export function DashboardScreen() {
  const {
    currentUser,
    ponds,
    orders,
    revenueEntries,
    activityLogs,
    navigate,
  } = useLeleQu();

  if (!currentUser) return null;

  const visiblePonds = getVisiblePonds(currentUser, ponds);

  const totalFishCount = visiblePonds.reduce((sum, p) => sum + p.population, 0);
  const totalBiomassKg = visiblePonds.reduce((sum, p) => sum + p.estimatedWeightKg, 0);
  const normalPondCount = visiblePonds.filter((p) => p.status === 'Normal').length;
  const attentionPonds = visiblePonds.filter((p) => p.status !== 'Normal');

  const activeOrders = orders.filter(
    (o) => o.status === 'Menunggu' || o.status === 'Diproses' || o.status === 'Siap Kirim'
  );
  const monthlyRevenue = revenueEntries.reduce((sum, r) => sum + r.amount, 0);

  const visiblePondIds = new Set(visiblePonds.map((p) => p.id));
  const visibleLogs =
    currentUser.role === 'ADMIN'
      ? activityLogs.slice(0, 5)
      : activityLogs
          .filter((log) => !log.pondId || visiblePondIds.has(log.pondId))
          .slice(0, 5);

  const showRevenue = canViewRevenue(currentUser.role);
  const showOrders = canManageOrders(currentUser.role);
  const isAdmin = currentUser.role === 'ADMIN';

  return (
    <div className="space-y-6">
      {/* Greeting & Quick Module Actions */}
      <section className="bg-[#134E35] text-white rounded-2xl p-5 sm:p-7 flex flex-col md:flex-row md:items-center md:justify-between gap-5">
        <div className="space-y-1.5 max-w-xl">
          <p className="text-xs font-medium text-[#A7F3D0]">
            {getRoleDisplayName(currentUser.role)} · {currentUser.jobTitle}
          </p>
          <h2 className="text-xl sm:text-2xl font-bold text-white">
            Halo, {currentUser.name}
          </h2>
          <p className="text-sm text-[#D6ECE0]">
            {isAdmin
              ? `${normalPondCount} dari ${visiblePonds.length} kolam dalam kondisi normal · ${activeOrders.length} pesanan aktif menunggu pengiriman.`
              : `Tugas operasional hari ini: pantau ${visiblePonds.length} kolam tanggung jawab Anda. ${
                  attentionPonds.length > 0
                    ? `${attentionPonds.length} kolam memerlukan pemeriksaan segera.`
                    : 'Seluruh kolam tugas Anda dalam kondisi normal.'
                }`}
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2.5 shrink-0">
          {isAdmin ? (
            <>
              <button
                type="button"
                onClick={() => navigate('ponds')}
                className="min-h-[44px] px-4 py-2.5 rounded-xl bg-white text-[#134E35] text-sm font-semibold hover:bg-[#E9F5EE] transition-colors inline-flex items-center gap-2 cursor-pointer whitespace-nowrap"
              >
                <Waves className="w-4 h-4" aria-hidden="true" />
                Monitoring Kolam
              </button>
              <button
                type="button"
                onClick={() => navigate('stock')}
                className="min-h-[44px] px-4 py-2.5 rounded-xl bg-[#1B7A50] text-white border border-white/20 text-sm font-semibold hover:bg-[#228B5D] transition-colors inline-flex items-center gap-2 cursor-pointer whitespace-nowrap"
              >
                <Boxes className="w-4 h-4" aria-hidden="true" />
                Kelola Stok
              </button>
            </>
          ) : (
            <>
              <button
                type="button"
                onClick={() => navigate('monitoring')}
                className="min-h-[44px] px-4 py-2.5 rounded-xl bg-white text-[#134E35] text-sm font-semibold hover:bg-[#E9F5EE] transition-colors inline-flex items-center gap-2 cursor-pointer whitespace-nowrap"
              >
                <Droplets className="w-4 h-4" aria-hidden="true" />
                Catat Monitoring
              </button>
              <button
                type="button"
                onClick={() => navigate('ponds')}
                className="min-h-[44px] px-4 py-2.5 rounded-xl bg-[#1B7A50] text-white border border-white/20 text-sm font-semibold hover:bg-[#228B5D] transition-colors inline-flex items-center gap-2 cursor-pointer whitespace-nowrap"
              >
                <Waves className="w-4 h-4" aria-hidden="true" />
                Daftar Kolam Tugas
              </button>
            </>
          )}
        </div>
      </section>

      {/* Primary KPI Grid */}
      <section
        aria-label="Metrik Utama"
        className={`grid grid-cols-2 ${
          showRevenue ? 'lg:grid-cols-4' : 'lg:grid-cols-3'
        } gap-3.5 sm:gap-4`}
      >
        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
          <div className="flex items-center justify-between gap-2 text-xs font-medium text-[#546E5F]">
            <span>{isAdmin ? 'Jumlah Kolam' : 'Kolam Tanggung Jawab'}</span>
            <Waves className="w-4 h-4 text-[#1B7A50]" aria-hidden="true" />
          </div>
          <p className="text-2xl sm:text-3xl font-bold text-[#11241A] mt-2 font-mono tabular-nums">
            {visiblePonds.length}
          </p>
          <p className="text-xs text-[#546E5F] mt-1">
            {normalPondCount} normal · {attentionPonds.length} perlu perhatian
          </p>
        </div>

        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
          <div className="flex items-center justify-between gap-2 text-xs font-medium text-[#546E5F]">
            <span>Estimasi Populasi</span>
            <Boxes className="w-4 h-4 text-[#1B7A50]" aria-hidden="true" />
          </div>
          <p className="text-2xl sm:text-3xl font-bold text-[#11241A] mt-2 font-mono tabular-nums">
            {formatNumber(totalFishCount)}
          </p>
          <p className="text-xs text-[#546E5F] mt-1 font-mono tabular-nums">
            Est. {formatNumber(Math.round(totalBiomassKg))} kg total berat
          </p>
        </div>

        {showOrders ? (
          <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
            <div className="flex items-center justify-between gap-2 text-xs font-medium text-[#546E5F]">
              <span>Ringkasan Pesanan</span>
              <ShoppingBag className="w-4 h-4 text-[#1B7A50]" aria-hidden="true" />
            </div>
            <p className="text-2xl sm:text-3xl font-bold text-[#11241A] mt-2 font-mono tabular-nums">
              {activeOrders.length}
            </p>
            <p className="text-xs text-[#546E5F] mt-1 font-mono tabular-nums">
              {formatNumber(activeOrders.reduce((s, o) => s + o.weightKg, 0))} kg aktif diproses
            </p>
          </div>
        ) : (
          <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5 col-span-2 lg:col-span-1">
            <div className="flex items-center justify-between gap-2 text-xs font-medium text-[#546E5F]">
              <span>Kondisi Kolam</span>
              <CheckCircle2 className="w-4 h-4 text-[#1B7A50]" aria-hidden="true" />
            </div>
            <p className="text-2xl sm:text-3xl font-bold text-[#11241A] mt-2 font-mono tabular-nums">
              {normalPondCount}/{visiblePonds.length}
            </p>
            <p className="text-xs text-[#546E5F] mt-1">
              Kolam dalam kondisi normal
            </p>
          </div>
        )}

        {showRevenue && (
          <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 sm:p-5">
            <div className="flex items-center justify-between gap-2 text-xs font-medium text-[#546E5F]">
              <span>Ringkasan Pendapatan</span>
              <Wallet className="w-4 h-4 text-[#1B7A50]" aria-hidden="true" />
            </div>
            <p className="text-xl sm:text-2xl font-bold text-[#134E35] mt-2 font-mono tabular-nums truncate">
              {formatIDR(monthlyRevenue)}
            </p>
            <p className="text-xs text-[#546E5F] mt-1 font-mono tabular-nums">
              {revenueEntries.length} transaksi selesai
            </p>
          </div>
        )}
      </section>

      {/* Main Two-Column Operational Split */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        {/* Left: Pond Conditions */}
        <section className="lg:col-span-7 space-y-4">
          <div className="flex items-center justify-between gap-2">
            <div>
              <h3 className="text-base sm:text-lg font-bold text-[#11241A]">
                {isAdmin ? 'Monitoring Kolam Terkini' : 'Kolam Tanggung Jawab Anda'}
              </h3>
              <p className="text-xs text-[#546E5F]">
                Ringkasan status dan estimasi populasi kolam budidaya
              </p>
            </div>
            <button
              type="button"
              onClick={() => navigate('ponds')}
              className="min-h-[40px] px-3 py-1.5 rounded-lg text-xs font-semibold text-[#134E35] hover:bg-[#E9F5EE] inline-flex items-center gap-1 cursor-pointer whitespace-nowrap"
            >
              Lihat Kolam
              <ArrowRight className="w-3.5 h-3.5" aria-hidden="true" />
            </button>
          </div>

          <div className="bg-white border border-[#DCE8E0] rounded-2xl divide-y divide-[#E9F2EC]">
            {visiblePonds.slice(0, 4).map((pond) => (
              <div
                key={pond.id}
                className="p-4 sm:p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4 hover:bg-[#F9FCFA] transition-colors"
              >
                <div className="min-w-0 space-y-1.5">
                  <div className="flex flex-wrap items-center gap-2.5">
                    <span className="text-sm sm:text-base font-bold text-[#11241A]">
                      {pond.name}
                    </span>
                    <PondStatusLabel status={pond.status} />
                  </div>
                  <p className="text-xs text-[#546E5F]">
                    {pond.code} · {pond.fishStage} · {pond.location} · Est. {formatNumber(pond.population)} ekor ({pond.estimatedWeightKg} kg)
                  </p>
                </div>

                <button
                  type="button"
                  onClick={() => navigate('monitoring', { pondId: pond.id })}
                  className="min-h-[44px] px-4 py-2 rounded-xl border border-[#CBE0D3] bg-[#F6FAF7] hover:bg-[#E4F2EA] text-xs font-semibold text-[#134E35] transition-colors shrink-0 cursor-pointer whitespace-nowrap"
                >
                  Periksa Kolam
                </button>
              </div>
            ))}
          </div>
        </section>

        {/* Right: Active Orders (Admin) + Recent Activity */}
        <section className="lg:col-span-5 space-y-6">
          {showOrders && (
            <div className="space-y-3">
              <div className="flex items-center justify-between gap-2">
                <h3 className="text-base sm:text-lg font-bold text-[#11241A]">
                  Pesanan Pelanggan Aktif
                </h3>
                <button
                  type="button"
                  onClick={() => navigate('orders')}
                  className="min-h-[40px] px-3 py-1.5 rounded-lg text-xs font-semibold text-[#134E35] hover:bg-[#E9F5EE] inline-flex items-center gap-1 cursor-pointer whitespace-nowrap"
                >
                  Kelola
                  <ArrowRight className="w-3.5 h-3.5" aria-hidden="true" />
                </button>
              </div>

              <div className="bg-white border border-[#DCE8E0] rounded-2xl divide-y divide-[#E9F2EC]">
                {activeOrders.slice(0, 3).map((order) => (
                  <button
                    key={order.id}
                    type="button"
                    onClick={() => navigate('orders')}
                    className="w-full text-left p-4 hover:bg-[#F9FCFA] transition-colors flex items-center justify-between gap-3 cursor-pointer"
                  >
                    <div className="min-w-0">
                      <p className="text-sm font-semibold text-[#11241A] truncate">
                        {order.customerName}
                      </p>
                      <p className="text-xs text-[#546E5F] mt-0.5 font-mono tabular-nums">
                        {order.orderNumber} · {order.weightKg} kg · {formatIDR(order.totalAmount)}
                      </p>
                    </div>
                    <OrderStatusLabel status={order.status} />
                  </button>
                ))}
              </div>
            </div>
          )}

          {/* Recent Activity Feed */}
          <div className="space-y-3">
            <div className="flex items-center justify-between gap-2">
              <h3 className="text-base sm:text-lg font-bold text-[#11241A]">
                {isAdmin ? 'Aktivitas Terbaru' : 'Monitoring & Aktivitas Terbaru'}
              </h3>
              {isAdmin && (
                <button
                  type="button"
                  onClick={() => navigate('history')}
                  className="min-h-[40px] px-3 py-1.5 rounded-lg text-xs font-semibold text-[#134E35] hover:bg-[#E9F5EE] inline-flex items-center gap-1 cursor-pointer whitespace-nowrap"
                >
                  Lihat Semua
                  <ArrowRight className="w-3.5 h-3.5" aria-hidden="true" />
                </button>
              )}
            </div>

            <div className="bg-white border border-[#DCE8E0] rounded-2xl divide-y divide-[#E9F2EC]">
              {visibleLogs.map((log) => (
                <div key={log.id} className="p-4 space-y-1">
                  <div className="flex items-center justify-between gap-2 text-xs text-[#546E5F]">
                    <span className="font-semibold text-[#134E35]">{log.category}</span>
                    <span className="font-mono tabular-nums">
                      {formatDateTimeID(log.timestamp)}
                    </span>
                  </div>
                  <p className="text-sm font-semibold text-[#11241A]">{log.action}</p>
                  <p className="text-xs text-[#546E5F] leading-relaxed">{log.detail}</p>
                  <p className="text-[11px] text-[#6B8576]">Oleh {log.actorName}</p>
                </div>
              ))}
            </div>
          </div>
        </section>
      </div>
    </div>
  );
}
