import React, { useState } from 'react';
import { Check, Plus, ShieldCheck, UserCheck } from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import { UserAccount } from '../../types/lelequ';
import { canManageUsers, getRoleDisplayName } from '../../utils/rbac';
import { EmptyState } from '../ui/EmptyState';
import { ModalDrawer } from '../ui/ModalDrawer';

export function UsersScreen() {
  const {
    currentUser,
    users,
    ponds,
    addUserAccount,
    toggleUserActive,
    updateUserAssignedPonds,
  } = useLeleQu();

  const [addOpen, setAddOpen] = useState(false);
  const [assignUser, setAssignUser] = useState<UserAccount | null>(null);
  const [selectedPondIds, setSelectedPondIds] = useState<string[]>([]);

  // New user form
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('password123');
  const [jobTitle, setJobTitle] = useState('Teknisi Kolam');
  const [phone, setPhone] = useState('');
  const [newPondIds, setNewPondIds] = useState<string[]>([]);
  const [formError, setFormError] = useState<string | null>(null);

  if (!currentUser || !canManageUsers(currentUser.role)) {
    return (
      <EmptyState
        title="Akses Dibatasi"
        description="Manajemen akun pegawai dan hak akses hanya dapat dikelola oleh Admin / Manager."
      />
    );
  }

  const handleOpenAssign = (user: UserAccount) => {
    setAssignUser(user);
    setSelectedPondIds(user.assignedPondIds);
  };

  const togglePondSelection = (
    list: string[],
    setList: React.Dispatch<React.SetStateAction<string[]>>,
    pondId: string
  ) => {
    setList(
      list.includes(pondId)
        ? list.filter((id) => id !== pondId)
        : [...list, pondId]
    );
  };

  const handleSaveNewUser = (e: React.FormEvent) => {
    e.preventDefault();
    setFormError(null);
    if (!name.trim() || !email.trim()) {
      setFormError('Nama lengkap dan email wajib diisi.');
      return;
    }
    const res = addUserAccount({
      name,
      email,
      password,
      jobTitle,
      phone,
      assignedPondIds: newPondIds,
    });
    if (!res.success && res.error) {
      setFormError(res.error);
      return;
    }
    setAddOpen(false);
    setName('');
    setEmail('');
    setPhone('');
    setNewPondIds([]);
  };

  const handleSaveAssign = () => {
    if (!assignUser) return;
    updateUserAssignedPonds(assignUser.id, selectedPondIds);
    setAssignUser(null);
  };

  return (
    <div className="space-y-5">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
          <h2 className="text-base sm:text-lg font-bold text-[#11241A]">
            Daftar Akun Pengguna &amp; Penugasan Kolam
          </h2>
          <p className="text-xs text-[#546E5F]">
            Pegawai hanya dapat mengakses monitoring dan stok pada kolam yang ditugaskan.
          </p>
        </div>

        <button
          type="button"
          onClick={() => {
            setFormError(null);
            setAddOpen(true);
          }}
          className="min-h-[44px] px-4 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold inline-flex items-center gap-1.5 cursor-pointer whitespace-nowrap w-fit"
        >
          <Plus className="w-4 h-4" aria-hidden="true" />
          Tambah Pegawai
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
        {users.map((user) => {
          const isAdmin = user.role === 'ADMIN';
          const assignedNames = ponds
            .filter((p) => user.assignedPondIds.includes(p.id))
            .map((p) => p.code);

          return (
            <article
              key={user.id}
              className="bg-white border border-[#DCE8E0] rounded-2xl p-5 flex flex-col justify-between gap-4"
            >
              <div className="space-y-3">
                <div className="flex items-start justify-between gap-3">
                  <div className="min-w-0">
                    <div className="flex items-center gap-1.5 text-xs font-semibold text-[#134E35]">
                      {isAdmin ? (
                        <ShieldCheck className="w-4 h-4" aria-hidden="true" />
                      ) : (
                        <UserCheck className="w-4 h-4" aria-hidden="true" />
                      )}
                      <span>{getRoleDisplayName(user.role)}</span>
                    </div>
                    <h3 className="text-base font-bold text-[#11241A] mt-1">
                      {user.name}
                    </h3>
                    <p className="text-xs text-[#546E5F]">{user.jobTitle}</p>
                  </div>

                  <span
                    className={`px-2.5 py-1 rounded-md text-xs font-medium shrink-0 ${
                      user.active
                        ? 'bg-[#DCFCE7] text-[#14532D]'
                        : 'bg-[#FEE2E2] text-[#991B1B]'
                    }`}
                  >
                    {user.active ? 'Aktif' : 'Nonaktif'}
                  </span>
                </div>

                <div className="text-xs text-[#546E5F] space-y-1 pt-2 border-t border-[#E9F2EC]">
                  <p>Email: {user.email}</p>
                  <p className="font-mono tabular-nums">Telepon: {user.phone || '-'}</p>
                  <p>
                    Kolam tugas:{' '}
                    <span className="font-medium text-[#11241A]">
                      {isAdmin
                        ? 'Seluruh Kolam (Akses Penuh)'
                        : assignedNames.length > 0
                        ? assignedNames.join(', ')
                        : 'Belum ada kolam ditugaskan'}
                    </span>
                  </p>
                </div>
              </div>

              {!isAdmin && (
                <div className="pt-3 border-t border-[#E9F2EC] flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => handleOpenAssign(user)}
                    className="flex-1 min-h-[42px] px-3 py-2 rounded-xl border border-[#CBE0D3] bg-[#F6FAF7] hover:bg-[#E4F2EA] text-xs font-semibold text-[#134E35] cursor-pointer whitespace-nowrap"
                  >
                    Atur Kolam Tugas
                  </button>
                  <button
                    type="button"
                    onClick={() => toggleUserActive(user.id)}
                    className={`min-h-[42px] px-3.5 py-2 rounded-xl text-xs font-semibold cursor-pointer whitespace-nowrap ${
                      user.active
                        ? 'border border-[#FECACA] text-[#B91C1C] hover:bg-[#FEE2E2]'
                        : 'bg-[#134E35] text-white hover:bg-[#1B6847]'
                    }`}
                  >
                    {user.active ? 'Nonaktifkan' : 'Aktifkan'}
                  </button>
                </div>
              )}
            </article>
          );
        })}
      </div>

      {/* Add Pegawai Modal */}
      <ModalDrawer
        open={addOpen}
        onClose={() => setAddOpen(false)}
        title="Tambah Akun Pegawai"
        subtitle="Pegawai baru akan memiliki akses operasional sesuai kolam yang ditugaskan"
      >
        <form onSubmit={handleSaveNewUser} className="space-y-4">
          {formError && (
            <div className="p-3 rounded-xl bg-[#FEE2E2] text-xs text-[#991B1B]">
              {formError}
            </div>
          )}

          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Nama Lengkap
            </label>
            <input
              type="text"
              required
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="Contoh: Agus Pratama"
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
            />
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Email Login
              </label>
              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="agus@lelequ.id"
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Kata Sandi Awal
              </label>
              <input
                type="text"
                required
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Jabatan / Area
              </label>
              <input
                type="text"
                value={jobTitle}
                onChange={(e) => setJobTitle(e.target.value)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Nomor Telepon
              </label>
              <input
                type="text"
                value={phone}
                onChange={(e) => setPhone(e.target.value)}
                placeholder="0812-xxxx-xxxx"
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono"
              />
            </div>
          </div>

          <div>
            <p className="text-xs font-medium text-[#1F3A2C] mb-2">
              Pilih Kolam Tanggung Jawab
            </p>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
              {ponds.map((pond) => {
                const checked = newPondIds.includes(pond.id);
                return (
                  <button
                    key={pond.id}
                    type="button"
                    onClick={() => togglePondSelection(newPondIds, setNewPondIds, pond.id)}
                    className={`min-h-[42px] px-3 py-2 rounded-xl border text-left text-xs font-medium flex items-center justify-between gap-2 cursor-pointer ${
                      checked
                        ? 'bg-[#E9F5EE] border-[#1B7A50] text-[#134E35]'
                        : 'bg-white border-[#DCE8E0] text-[#546E5F]'
                    }`}
                  >
                    <span className="truncate">{pond.name}</span>
                    {checked && <Check className="w-4 h-4 shrink-0" aria-hidden="true" />}
                  </button>
                );
              })}
            </div>
          </div>

          <div className="flex items-center justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={() => setAddOpen(false)}
              className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F]"
            >
              Batal
            </button>
            <button
              type="submit"
              className="min-h-[44px] px-5 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold cursor-pointer"
            >
              Buat Akun Pegawai
            </button>
          </div>
        </form>
      </ModalDrawer>

      {/* Assign Ponds Modal */}
      <ModalDrawer
        open={Boolean(assignUser)}
        onClose={() => setAssignUser(null)}
        title={`Atur Kolam Tugas — ${assignUser?.name ?? ''}`}
        subtitle="Pilih kolam yang dapat dipantau dan dikelola pegawai ini"
      >
        <div className="space-y-4">
          <div className="space-y-2">
            {ponds.map((pond) => {
              const checked = selectedPondIds.includes(pond.id);
              return (
                <button
                  key={pond.id}
                  type="button"
                  onClick={() =>
                    togglePondSelection(selectedPondIds, setSelectedPondIds, pond.id)
                  }
                  className={`w-full min-h-[48px] px-4 py-2.5 rounded-xl border text-left flex items-center justify-between gap-3 cursor-pointer ${
                    checked
                      ? 'bg-[#E9F5EE] border-[#1B7A50] text-[#134E35]'
                      : 'bg-white border-[#DCE8E0] text-[#11241A]'
                  }`}
                >
                  <div>
                    <p className="text-sm font-semibold">{pond.name}</p>
                    <p className="text-xs text-[#546E5F]">
                      {pond.code} · {pond.location}
                    </p>
                  </div>
                  {checked && <Check className="w-5 h-5 shrink-0" aria-hidden="true" />}
                </button>
              );
            })}
          </div>

          <div className="flex items-center justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={() => setAssignUser(null)}
              className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F]"
            >
              Batal
            </button>
            <button
              type="button"
              onClick={handleSaveAssign}
              className="min-h-[44px] px-5 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold cursor-pointer"
            >
              Simpan Penugasan
            </button>
          </div>
        </div>
      </ModalDrawer>
    </div>
  );
}
