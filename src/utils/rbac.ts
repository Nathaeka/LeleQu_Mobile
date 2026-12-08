import { ModuleId, Pond, UserAccount, UserRole } from '../types/lelequ';

export interface NavItemConfig {
  id: ModuleId;
  label: string;
  shortLabel: string;
  allowedRoles: UserRole[];
}

export const MODULE_CONFIG: NavItemConfig[] = [
  {
    id: 'dashboard',
    label: 'Beranda',
    shortLabel: 'Beranda',
    allowedRoles: ['ADMIN', 'PEGAWAI'],
  },
  {
    id: 'ponds',
    label: 'Kolam',
    shortLabel: 'Kolam',
    allowedRoles: ['ADMIN', 'PEGAWAI'],
  },
  {
    id: 'monitoring',
    label: 'Monitoring',
    shortLabel: 'Monitoring',
    allowedRoles: ['PEGAWAI', 'ADMIN'],
  },
  {
    id: 'stock',
    label: 'Stok',
    shortLabel: 'Stok',
    allowedRoles: ['ADMIN'],
  },
  {
    id: 'orders',
    label: 'Pesanan',
    shortLabel: 'Pesanan',
    allowedRoles: ['ADMIN'],
  },
  {
    id: 'more',
    label: 'Lainnya',
    shortLabel: 'Lainnya',
    allowedRoles: ['ADMIN'],
  },
  {
    id: 'profile',
    label: 'Profil',
    shortLabel: 'Profil',
    allowedRoles: ['PEGAWAI', 'ADMIN'],
  },
  {
    id: 'revenue',
    label: 'Pendapatan',
    shortLabel: 'Pendapatan',
    allowedRoles: ['ADMIN'],
  },
  {
    id: 'history',
    label: 'Riwayat Aktivitas',
    shortLabel: 'Riwayat',
    allowedRoles: ['ADMIN', 'PEGAWAI'],
  },
  {
    id: 'users',
    label: 'Manajemen Pegawai',
    shortLabel: 'Pegawai',
    allowedRoles: ['ADMIN'],
  },
];

export function canAccessModule(role: UserRole, moduleId: ModuleId): boolean {
  const found = MODULE_CONFIG.find((item) => item.id === moduleId);
  if (!found) return false;
  return found.allowedRoles.includes(role);
}

export function getPrimaryNavModules(role: UserRole): NavItemConfig[] {
  if (role === 'ADMIN') {
    const ids: ModuleId[] = ['dashboard', 'ponds', 'stock', 'orders', 'more'];
    return ids
      .map((id) => MODULE_CONFIG.find((m) => m.id === id))
      .filter((m): m is NavItemConfig => Boolean(m));
  }
  const ids: ModuleId[] = ['dashboard', 'ponds', 'monitoring', 'profile'];
  return ids
    .map((id) => MODULE_CONFIG.find((m) => m.id === id))
    .filter((m): m is NavItemConfig => Boolean(m));
}

export function getAllowedModules(role: UserRole): NavItemConfig[] {
  return MODULE_CONFIG.filter((item) => item.allowedRoles.includes(role));
}

export function canManagePonds(role: UserRole): boolean {
  return role === 'ADMIN';
}

export function canManageOrders(role: UserRole): boolean {
  return role === 'ADMIN';
}

export function canViewRevenue(role: UserRole): boolean {
  return role === 'ADMIN';
}

export function canManageUsers(role: UserRole): boolean {
  return role === 'ADMIN';
}

export function getVisiblePonds(user: UserAccount, ponds: Pond[]): Pond[] {
  if (user.role === 'ADMIN') return ponds;
  return ponds.filter((pond) => user.assignedPondIds.includes(pond.id));
}

export function canAccessPond(user: UserAccount, pondId: string): boolean {
  if (user.role === 'ADMIN') return true;
  return user.assignedPondIds.includes(pondId);
}

export function getRoleDisplayName(role: UserRole): string {
  return role === 'ADMIN' ? 'Admin / Manager' : 'Pegawai';
}

export function formatIDR(amount: number): string {
  return new Intl.NumberFormat('id-ID', {
    style: 'currency',
    currency: 'IDR',
    maximumFractionDigits: 0,
  }).format(amount);
}

export function formatNumber(val: number): string {
  return new Intl.NumberFormat('id-ID').format(val);
}

export function formatDateID(isoString: string): string {
  const date = new Date(isoString);
  if (Number.isNaN(date.getTime())) return isoString;
  return new Intl.DateTimeFormat('id-ID', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  }).format(date);
}

export function formatDateTimeID(isoString: string): string {
  const date = new Date(isoString);
  if (Number.isNaN(date.getTime())) return isoString;
  return new Intl.DateTimeFormat('id-ID', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  }).format(date);
}
