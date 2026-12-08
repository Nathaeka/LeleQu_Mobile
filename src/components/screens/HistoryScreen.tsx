import { useMemo, useState } from 'react';
import { Search } from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import { ActivityCategory } from '../../types/lelequ';
import { formatDateTimeID, getRoleDisplayName, getVisiblePonds } from '../../utils/rbac';
import { EmptyState } from '../ui/EmptyState';

export function HistoryScreen() {
  const { currentUser, activityLogs, ponds } = useLeleQu();
  const [categoryFilter, setCategoryFilter] = useState<'Semua' | ActivityCategory>('Semua');
  const [searchQuery, setSearchQuery] = useState('');

  if (!currentUser) return null;

  const isAdmin = currentUser.role === 'ADMIN';
  const visiblePondIds = new Set(getVisiblePonds(currentUser, ponds).map((p) => p.id));

  const availableCategories: Array<'Semua' | ActivityCategory> = isAdmin
    ? ['Semua', 'Monitoring', 'Stok', 'Pesanan', 'Kolam', 'Pengguna']
    : ['Semua', 'Monitoring', 'Stok'];

  const filteredLogs = useMemo(() => {
    return activityLogs.filter((log) => {
      if (!isAdmin) {
        if (log.category !== 'Monitoring' && log.category !== 'Stok') return false;
        if (log.pondId && !visiblePondIds.has(log.pondId)) return false;
      }
      const matchCat = categoryFilter === 'Semua' || log.category === categoryFilter;
      const q = searchQuery.trim().toLowerCase();
      const matchSearch =
        !q ||
        log.action.toLowerCase().includes(q) ||
        log.detail.toLowerCase().includes(q) ||
        log.actorName.toLowerCase().includes(q);
      return matchCat && matchSearch;
    });
  }, [activityLogs, isAdmin, visiblePondIds, categoryFilter, searchQuery]);

  return (
    <div className="space-y-5">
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
            placeholder="Cari aktivitas, pelaku, atau detail kolam..."
            className="w-full min-h-[44px] pl-10 pr-4 py-2 rounded-xl border border-[#DCE8E0] bg-white text-sm"
          />
        </div>

        <div className="flex items-center gap-1 p-1 rounded-xl bg-[#E7F2EB] overflow-x-auto">
          {availableCategories.map((cat) => (
            <button
              key={cat}
              type="button"
              onClick={() => setCategoryFilter(cat)}
              className={`min-h-[36px] px-3 py-1.5 rounded-lg text-xs font-medium whitespace-nowrap shrink-0 cursor-pointer ${
                categoryFilter === cat
                  ? 'bg-white text-[#134E35] shadow-xs font-semibold'
                  : 'text-[#4D6959]'
              }`}
            >
              {cat}
            </button>
          ))}
        </div>
      </div>

      {filteredLogs.length === 0 ? (
        <EmptyState
          title="Belum Ada Catatan Aktivitas"
          description="Aktivitas operasional kolam, mutasi stok, dan transaksi akan tercatat secara kronologis."
        />
      ) : (
        <div className="bg-white border border-[#DCE8E0] rounded-2xl divide-y divide-[#E9F2EC]">
          {filteredLogs.map((log) => (
            <div
              key={log.id}
              className="p-4 sm:p-5 flex flex-col sm:flex-row sm:items-start justify-between gap-2.5"
            >
              <div className="space-y-1">
                <div className="flex flex-wrap items-center gap-2 text-xs text-[#546E5F]">
                  <span className="font-semibold text-[#134E35]">{log.category}</span>
                  <span aria-hidden="true">·</span>
                  <span className="font-medium text-[#11241A]">{log.actorName}</span>
                  <span aria-hidden="true">·</span>
                  <span>{getRoleDisplayName(log.actorRole)}</span>
                </div>
                <p className="text-sm font-bold text-[#11241A]">{log.action}</p>
                <p className="text-xs sm:text-sm text-[#546E5F] leading-relaxed">
                  {log.detail}
                </p>
              </div>
              <span className="text-xs text-[#6B8576] font-mono tabular-nums shrink-0">
                {formatDateTimeID(log.timestamp)}
              </span>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
