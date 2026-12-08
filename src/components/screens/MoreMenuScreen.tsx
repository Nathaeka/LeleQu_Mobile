import {
  ChevronRight,
  ClipboardList,
  LogOut,
  RotateCcw,
  Users,
  Wallet,
} from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import { canAccessModule } from '../../utils/rbac';
import { EmptyState } from '../ui/EmptyState';

export function MoreMenuScreen() {
  const { currentUser, navigate, logout, resetDemoData } = useLeleQu();

  if (!currentUser || !canAccessModule(currentUser.role, 'more')) {
    return (
      <EmptyState
        title="Akses Dibatasi"
        description="Halaman Lainnya hanya tersedia untuk Admin / Manager."
      />
    );
  }

  const menuLinks = [
    {
      id: 'revenue' as const,
      title: 'Pendapatan & Penjualan',
      subtitle: 'Ringkasan omzet, grafik bulanan, dan ekspor laporan CSV',
      icon: Wallet,
    },
    {
      id: 'history' as const,
      title: 'Riwayat Aktivitas',
      subtitle: 'Catatan seluruh aktivitas kolam, stok, dan pesanan',
      icon: ClipboardList,
    },
    {
      id: 'users' as const,
      title: 'Manajemen Pegawai & Hak Akses',
      subtitle: 'Kelola akun pegawai dan penugasan kolam operasional',
      icon: Users,
    },
  ];

  return (
    <div className="space-y-6 max-w-3xl">
      <div className="bg-white border border-[#DCE8E0] rounded-2xl divide-y divide-[#E9F2EC]">
        {menuLinks.map((item) => {
          const Icon = item.icon;
          return (
            <button
              key={item.id}
              type="button"
              onClick={() => navigate(item.id)}
              className="w-full text-left p-4 sm:p-5 hover:bg-[#F9FCFA] transition-colors flex items-center justify-between gap-4 cursor-pointer"
            >
              <div className="flex items-center gap-3.5 min-w-0">
                <div className="w-10 h-10 rounded-xl bg-[#E4F2EA] text-[#134E35] flex items-center justify-center shrink-0">
                  <Icon className="w-5 h-5" aria-hidden="true" />
                </div>
                <div className="min-w-0">
                  <p className="text-sm sm:text-base font-bold text-[#11241A]">
                    {item.title}
                  </p>
                  <p className="text-xs text-[#546E5F] mt-0.5">{item.subtitle}</p>
                </div>
              </div>
              <ChevronRight className="w-5 h-5 text-[#6B8576] shrink-0" aria-hidden="true" />
            </button>
          );
        })}
      </div>

      <div className="bg-white border border-[#DCE8E0] rounded-2xl p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
          <p className="text-sm font-bold text-[#11241A]">Sesi Akun ({currentUser.name})</p>
          <p className="text-xs text-[#546E5F] mt-0.5">
            Username: {currentUser.username} · Admin / Manager
          </p>
        </div>
        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={resetDemoData}
            className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-xs font-semibold text-[#11241A] hover:bg-[#F6FAF7] inline-flex items-center gap-1.5 cursor-pointer"
          >
            <RotateCcw className="w-4 h-4" aria-hidden="true" />
            Reset Data
          </button>
          <button
            type="button"
            onClick={logout}
            className="min-h-[44px] px-4 py-2 rounded-xl bg-[#FEE2E2] text-xs font-semibold text-[#991B1B] hover:bg-[#FECACA] inline-flex items-center gap-1.5 cursor-pointer"
          >
            <LogOut className="w-4 h-4" aria-hidden="true" />
            Keluar
          </button>
        </div>
      </div>
    </div>
  );
}
