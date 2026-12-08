import React, { useState } from 'react';
import {
  AlertTriangle,
  Boxes,
  ClipboardList,
  Droplets,
  Fish,
  LayoutDashboard,
  LogOut,
  Menu,
  RotateCcw,
  ShoppingBag,
  UserCircle2,
  Users,
  Wallet,
  Waves,
  X,
} from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import { ModuleId } from '../../types/lelequ';
import {
  getPrimaryNavModules,
  getRoleDisplayName,
  MODULE_CONFIG,
} from '../../utils/rbac';
import { ModalDrawer } from '../ui/ModalDrawer';

function getModuleIcon(id: ModuleId, className = 'w-5 h-5') {
  switch (id) {
    case 'dashboard':
      return <LayoutDashboard className={className} aria-hidden="true" />;
    case 'ponds':
      return <Waves className={className} aria-hidden="true" />;
    case 'monitoring':
      return <Droplets className={className} aria-hidden="true" />;
    case 'stock':
      return <Boxes className={className} aria-hidden="true" />;
    case 'orders':
      return <ShoppingBag className={className} aria-hidden="true" />;
    case 'more':
      return <Menu className={className} aria-hidden="true" />;
    case 'profile':
      return <UserCircle2 className={className} aria-hidden="true" />;
    case 'revenue':
      return <Wallet className={className} aria-hidden="true" />;
    case 'history':
      return <ClipboardList className={className} aria-hidden="true" />;
    case 'users':
      return <Users className={className} aria-hidden="true" />;
  }
}

export function AppShell({ children }: { children: React.ReactNode }) {
  const {
    currentUser,
    activeModule,
    navigate,
    logout,
    accessAlert,
    dismissAccessAlert,
    toastMessage,
    dismissToast,
    resetDemoData,
  } = useLeleQu();

  const [accountSheetOpen, setAccountSheetOpen] = useState(false);

  if (!currentUser) return null;

  const primaryNav = getPrimaryNavModules(currentUser.role);
  const currentNav =
    MODULE_CONFIG.find((m) => m.id === activeModule) ?? primaryNav[0];
  const isAdmin = currentUser.role === 'ADMIN';

  const initials = currentUser.name
    .split(' ')
    .slice(0, 2)
    .map((p) => p[0])
    .join('')
    .toUpperCase();

  return (
    <div className="min-h-screen bg-[#F6FAF7] flex flex-col lg:flex-row">
      {/* Desktop Left Sidebar */}
      <aside className="hidden lg:flex lg:flex-col lg:w-64 lg:fixed lg:inset-y-0 bg-[#134E35] text-white z-30">
        <div className="px-5 h-16 flex items-center gap-3 border-b border-white/10 shrink-0">
          <div className="w-9 h-9 rounded-xl bg-white/15 flex items-center justify-center">
            <Fish className="w-5 h-5 text-[#A7F3D0]" aria-hidden="true" />
          </div>
          <span className="text-lg font-bold tracking-tight font-['Plus_Jakarta_Sans'] whitespace-nowrap">
            LeleQu
          </span>
        </div>

        <nav aria-label="Navigasi utama" className="flex-1 px-3 py-4 space-y-1 overflow-y-auto">
          {primaryNav.map((item) => {
            const isMoreChild =
              item.id === 'more' &&
              ['revenue', 'history', 'users'].includes(activeModule);
            const active = activeModule === item.id || isMoreChild;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => navigate(item.id)}
                className={`w-full min-h-[44px] flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-medium transition-colors cursor-pointer whitespace-nowrap ${
                  active
                    ? 'bg-white text-[#134E35] shadow-xs'
                    : 'text-[#D6ECE0] hover:bg-white/10 hover:text-white'
                }`}
              >
                {getModuleIcon(item.id, 'w-[18px] h-[18px] shrink-0')}
                <span className="truncate">{item.label}</span>
              </button>
            );
          })}
        </nav>

        <div className="p-3 border-t border-white/10 space-y-2">
          <div className="p-3 rounded-xl bg-[#0E3B28] flex items-center gap-3">
            {currentUser.avatarUrl ? (
              <img
                src={currentUser.avatarUrl}
                alt={currentUser.name}
                referrerPolicy="no-referrer"
                className="w-10 h-10 rounded-full object-cover shrink-0 border border-white/20"
              />
            ) : (
              <div className="w-10 h-10 rounded-full bg-[#1B7A50] text-white font-semibold text-sm flex items-center justify-center shrink-0">
                {initials}
              </div>
            )}
            <div className="min-w-0">
              <p className="text-sm font-semibold text-white truncate">{currentUser.name}</p>
              <p className="text-xs text-[#A7D7BE] truncate">
                {getRoleDisplayName(currentUser.role)}
              </p>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-1.5">
            <button
              type="button"
              onClick={resetDemoData}
              title="Kembalikan data awal"
              className="min-h-[40px] px-2.5 py-2 rounded-xl text-xs font-medium text-[#CBE7D8] hover:bg-white/10 hover:text-white flex items-center justify-center gap-1.5 transition-colors cursor-pointer whitespace-nowrap"
            >
              <RotateCcw className="w-3.5 h-3.5" aria-hidden="true" />
              Reset Data
            </button>
            <button
              type="button"
              onClick={logout}
              className="min-h-[40px] px-2.5 py-2 rounded-xl text-xs font-medium text-[#FECACA] hover:bg-[#991B1B]/40 hover:text-white flex items-center justify-center gap-1.5 transition-colors cursor-pointer whitespace-nowrap"
            >
              <LogOut className="w-3.5 h-3.5" aria-hidden="true" />
              Keluar
            </button>
          </div>
        </div>
      </aside>

      {/* Main Content Wrapper */}
      <div className="flex-1 lg:pl-64 flex flex-col min-h-screen">
        {/* Top Bar */}
        <header className="sticky top-0 z-20 h-14 lg:h-16 bg-white/95 backdrop-blur-md border-b border-[#DCE8E0] px-4 lg:px-8 flex items-center justify-between gap-4">
          <div className="flex items-center gap-3 min-w-0">
            <div className="lg:hidden w-8 h-8 rounded-lg bg-[#134E35] flex items-center justify-center shrink-0">
              <Fish className="w-4 h-4 text-[#A7F3D0]" aria-hidden="true" />
            </div>
            <h1 className="text-base lg:text-lg font-bold text-[#11241A] truncate">
              {currentNav?.label ?? 'LeleQu'}
            </h1>
          </div>

          <div className="flex items-center gap-3 shrink-0">
            <div className="hidden sm:flex items-center gap-2 text-xs text-[#546E5F]">
              <span className="font-medium text-[#11241A]">{currentUser.name}</span>
              <span aria-hidden="true">·</span>
              <span>{getRoleDisplayName(currentUser.role)}</span>
            </div>

            <button
              type="button"
              onClick={() => setAccountSheetOpen(true)}
              aria-label="Informasi akun"
              className="lg:hidden min-h-[44px] min-w-[44px] flex items-center justify-center rounded-xl hover:bg-[#EDF6F0]"
            >
              {currentUser.avatarUrl ? (
                <img
                  src={currentUser.avatarUrl}
                  alt={currentUser.name}
                  referrerPolicy="no-referrer"
                  className="w-8 h-8 rounded-full object-cover border border-[#CBE0D3]"
                />
              ) : (
                <div className="w-8 h-8 rounded-full bg-[#134E35] text-white text-xs font-semibold flex items-center justify-center">
                  {initials}
                </div>
              )}
            </button>
          </div>
        </header>

        {/* RBAC Access Denied Alert */}
        {accessAlert && (
          <div className="px-4 lg:px-8 pt-4">
            <div
              role="alert"
              className="max-w-7xl mx-auto p-3.5 rounded-xl bg-[#FEF3C7] border border-[#FDE68A] text-sm text-[#92400E] flex items-center justify-between gap-3"
            >
              <div className="flex items-center gap-2.5">
                <AlertTriangle className="w-4 h-4 shrink-0 text-[#B45309]" aria-hidden="true" />
                <span>{accessAlert}</span>
              </div>
              <button
                type="button"
                onClick={dismissAccessAlert}
                aria-label="Tutup peringatan"
                className="min-h-[36px] min-w-[36px] flex items-center justify-center rounded-lg hover:bg-black/5"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
          </div>
        )}

        {/* Main Scrollable Viewport */}
        <main className="flex-1 px-4 py-5 lg:px-8 lg:py-7 pb-24 lg:pb-10 max-w-7xl w-full mx-auto">
          {children}
        </main>
      </div>

      {/* Mobile Bottom Navigation Bar */}
      <nav
        aria-label="Navigasi bawah"
        className="lg:hidden fixed bottom-0 left-0 right-0 z-30 bg-white/95 backdrop-blur-md border-t border-[#DCE8E0] pb-safe"
      >
        <div
          className={`grid ${
            isAdmin ? 'grid-cols-5' : 'grid-cols-4'
          } items-center h-16 px-1`}
        >
          {primaryNav.map((item) => {
            const isMoreChild =
              item.id === 'more' &&
              ['revenue', 'history', 'users'].includes(activeModule);
            const active = activeModule === item.id || isMoreChild;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => navigate(item.id)}
                className={`min-h-[48px] flex flex-col items-center justify-center gap-0.5 rounded-xl transition-colors ${
                  active ? 'text-[#134E35]' : 'text-[#627D6D]'
                }`}
              >
                {getModuleIcon(item.id, `w-5 h-5 ${active ? 'stroke-[2.3]' : 'stroke-[1.8]'}`)}
                <span
                  className={`text-[11px] leading-tight whitespace-nowrap ${
                    active ? 'font-semibold' : 'font-medium'
                  }`}
                >
                  {item.shortLabel}
                </span>
              </button>
            );
          })}
        </div>
      </nav>

      {/* Mobile Account Sheet */}
      <ModalDrawer
        open={accountSheetOpen}
        onClose={() => setAccountSheetOpen(false)}
        title="Profil Pengguna"
        subtitle={getRoleDisplayName(currentUser.role)}
      >
        <div className="space-y-4">
          <div className="flex items-center gap-3.5 p-3.5 rounded-xl bg-[#F6FAF7] border border-[#DCE8E0]">
            {currentUser.avatarUrl ? (
              <img
                src={currentUser.avatarUrl}
                alt={currentUser.name}
                referrerPolicy="no-referrer"
                className="w-12 h-12 rounded-full object-cover border border-[#CBE0D3]"
              />
            ) : (
              <div className="w-12 h-12 rounded-full bg-[#134E35] text-white font-semibold flex items-center justify-center">
                {initials}
              </div>
            )}
            <div className="min-w-0">
              <p className="text-base font-semibold text-[#11241A] truncate">
                {currentUser.name}
              </p>
              <p className="text-xs text-[#546E5F] truncate">{currentUser.jobTitle}</p>
              <p className="text-xs text-[#546E5F] font-mono truncate mt-0.5">
                @{currentUser.username}
              </p>
            </div>
          </div>

          <div className="grid grid-cols-1 gap-2">
            <button
              type="button"
              onClick={() => {
                resetDemoData();
                setAccountSheetOpen(false);
              }}
              className="w-full min-h-[46px] px-4 py-2.5 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#11241A] hover:bg-[#F6FAF7] flex items-center justify-center gap-2"
            >
              <RotateCcw className="w-4 h-4" aria-hidden="true" />
              Kembalikan Data Simulasi Awal
            </button>
            <button
              type="button"
              onClick={() => {
                setAccountSheetOpen(false);
                logout();
              }}
              className="w-full min-h-[46px] px-4 py-2.5 rounded-xl bg-[#FEE2E2] text-sm font-semibold text-[#991B1B] hover:bg-[#FECACA] flex items-center justify-center gap-2"
            >
              <LogOut className="w-4 h-4" aria-hidden="true" />
              Keluar dari Akun
            </button>
          </div>
        </div>
      </ModalDrawer>

      {/* Toast Notification */}
      {toastMessage && (
        <div
          role="status"
          className="fixed bottom-20 lg:bottom-6 right-4 lg:right-6 z-50 max-w-sm bg-[#134E35] text-white px-4 py-3 rounded-xl shadow-lg flex items-center justify-between gap-3 text-sm"
        >
          <span>{toastMessage}</span>
          <button
            type="button"
            onClick={dismissToast}
            aria-label="Tutup notifikasi"
            className="text-white/80 hover:text-white p-1"
          >
            <X className="w-4 h-4" />
          </button>
        </div>
      )}
    </div>
  );
}
