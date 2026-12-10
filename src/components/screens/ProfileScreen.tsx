import { LogOut, RotateCcw, ShieldCheck, UserCheck } from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import { getRoleDisplayName, getVisiblePonds } from '../../utils/rbac';

export function ProfileScreen() {
  const { currentUser, ponds, logout, resetDemoData } = useLeleQu();

  if (!currentUser) return null;

  const visiblePonds = getVisiblePonds(currentUser, ponds);
  const isAdmin = currentUser.role === 'ADMIN';
  const initials = currentUser.name
    .split(' ')
    .slice(0, 2)
    .map((p) => p[0])
    .join('')
    .toUpperCase();

  return (
    <div className="space-y-5 max-w-2xl">
      <section className="bg-white border border-[#DCE8E0] rounded-2xl p-5 sm:p-6 flex items-center gap-4">
        {currentUser.avatarUrl ? (
          <img
            src={currentUser.avatarUrl}
            alt={currentUser.name}
            referrerPolicy="no-referrer"
            className="w-16 h-16 rounded-full object-cover border border-[#CBE0D3] shrink-0"
          />
        ) : (
          <div className="w-16 h-16 rounded-full bg-[#134E35] text-white text-lg font-bold flex items-center justify-center shrink-0">
            {initials}
          </div>
        )}
        <div className="min-w-0">
          <div className="flex items-center gap-1.5 text-xs font-semibold text-[#134E35]">
            {isAdmin ? (
              <ShieldCheck className="w-4 h-4" aria-hidden="true" />
            ) : (
              <UserCheck className="w-4 h-4" aria-hidden="true" />
            )}
            <span>{getRoleDisplayName(currentUser.role)}</span>
          </div>
          <h2 className="text-xl font-bold text-[#11241A] mt-0.5 truncate">
            {currentUser.name}
          </h2>
          <p className="text-sm text-[#546E5F]">{currentUser.jobTitle}</p>
        </div>
      </section>

      <section className="bg-white border border-[#DCE8E0] rounded-2xl p-5 sm:p-6 space-y-3">
        <h3 className="text-base font-bold text-[#11241A]">Informasi Akun &amp; Penugasan</h3>
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 text-sm pt-1">
          <div>
            <p className="text-xs text-[#546E5F]">Username</p>
            <p className="font-mono font-semibold text-[#11241A] mt-0.5">
              {currentUser.username}
            </p>
          </div>
          <div>
            <p className="text-xs text-[#546E5F]">No. Telepon</p>
            <p className="font-mono font-semibold text-[#11241A] mt-0.5">
              {currentUser.phone || '-'}
            </p>
          </div>
          <div className="sm:col-span-2">
            <p className="text-xs text-[#546E5F]">Kolam Tanggung Jawab</p>
            <p className="font-medium text-[#11241A] mt-0.5">
              {visiblePonds.map((p) => `${p.name} (${p.code})`).join(', ')}
            </p>
          </div>
        </div>
      </section>

      <section className="flex flex-col sm:flex-row gap-3">
        <button
          type="button"
          onClick={resetDemoData}
          className="min-h-[48px] px-5 py-2.5 rounded-xl border border-[#DCE8E0] bg-white hover:bg-[#F6FAF7] text-sm font-semibold text-[#11241A] inline-flex items-center justify-center gap-2 cursor-pointer"
        >
          <RotateCcw className="w-4 h-4" aria-hidden="true" />
          Reset Data Simulasi
        </button>
        <button
          type="button"
          onClick={logout}
          className="min-h-[48px] px-5 py-2.5 rounded-xl bg-[#B91C1C] hover:bg-[#991B1B] text-white text-sm font-semibold inline-flex items-center justify-center gap-2 cursor-pointer"
        >
          <LogOut className="w-4 h-4" aria-hidden="true" />
          Keluar ke Halaman Login
        </button>
      </section>
    </div>
  );
}
