import React, { useState } from 'react';
import { Eye, EyeOff, Fish, Lock, ShieldCheck, User, UserCheck } from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import { HERO_POND_IMAGE } from '../../data/mockData';

const DEMO_ACCOUNTS = [
  {
    name: 'Hendra Wijaya',
    roleLabel: 'Admin / Manager',
    scope: 'Menu: Beranda, Kolam, Stok, Pesanan, Lainnya',
    username: 'manager',
    password: '123456',
  },
  {
    name: 'Budi Santoso',
    roleLabel: 'Pegawai',
    scope: 'Menu: Beranda, Kolam, Monitoring, Profil',
    username: 'pegawai',
    password: '123456',
  },
];

export function LoginScreen() {
  const { login } = useLeleQu();
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [imageError, setImageError] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setErrorMsg(null);
    if (!username.trim()) {
      setErrorMsg('Username wajib diisi.');
      return;
    }
    if (!password.trim()) {
      setErrorMsg('Password wajib diisi.');
      return;
    }
    const res = login(username, password);
    if (!res.success && res.error) {
      setErrorMsg(res.error);
    }
  };

  const handleSelectDemo = (demoUsername: string, demoPassword: string) => {
    setUsername(demoUsername);
    setPassword(demoPassword);
    setErrorMsg(null);
  };

  return (
    <div className="min-h-screen bg-[#F6FAF7] flex flex-col lg:flex-row">
      {/* Brand & Aquaculture Visual Panel */}
      <div className="relative lg:w-[52%] xl:w-[55%] min-h-[220px] lg:min-h-screen bg-[#134E35] overflow-hidden flex flex-col justify-between p-6 sm:p-10 lg:p-14 text-white">
        {!imageError ? (
          <img
            src={HERO_POND_IMAGE}
            alt="Tambak budidaya ikan lele modern dengan kolam bioflok dan beton"
            referrerPolicy="no-referrer"
            onError={() => setImageError(true)}
            className="absolute inset-0 w-full h-full object-cover"
          />
        ) : (
          <div className="absolute inset-0 bg-gradient-to-br from-[#134E35] via-[#1B6847] to-[#0D3826]" />
        )}
        <div className="absolute inset-0 bg-gradient-to-t from-[#0A2B1D]/92 via-[#0F3D29]/55 to-[#0F3D29]/35" />

        <div className="relative z-10 flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl bg-white/15 backdrop-blur-md border border-white/25 flex items-center justify-center">
            <Fish className="w-5 h-5 text-[#A7F3D0]" aria-hidden="true" />
          </div>
          <span className="text-xl font-bold tracking-tight font-['Plus_Jakarta_Sans']">
            LeleQu
          </span>
        </div>

        <div className="relative z-10 mt-8 lg:mt-0 max-w-xl">
          <p className="text-xs font-medium text-[#A7F3D0] tracking-wide mb-2">
            Sistem Manajemen &amp; Monitoring Budidaya Ikan Lele
          </p>
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-bold leading-tight text-white">
            Kelola kolam, stok ikan, dan operasional budidaya lele secara terstruktur.
          </h1>
          <p className="text-sm sm:text-base text-[#D7EDE2] mt-3 leading-relaxed max-w-lg">
            Masuk menggunakan akun yang terdaftar. Hak akses menu dan dashboard akan disesuaikan otomatis berdasarkan peran Anda.
          </p>
        </div>
      </div>

      {/* Login Form Panel */}
      <div className="flex-1 flex items-center justify-center p-5 sm:p-10 lg:p-14">
        <div className="w-full max-w-md">
          <div className="bg-white border border-[#DCE8E0] rounded-2xl p-6 sm:p-8 shadow-xs">
            <div className="flex items-center gap-3 mb-5">
              <div className="w-11 h-11 rounded-xl bg-[#E4F2EA] text-[#134E35] flex items-center justify-center shrink-0">
                <Fish className="w-6 h-6" aria-hidden="true" />
              </div>
              <div>
                <h2 className="text-xl font-bold text-[#11241A]">Masuk ke LeleQu</h2>
                <p className="text-xs text-[#546E5F]">
                  Manajemen &amp; Monitoring Budidaya Ikan Lele
                </p>
              </div>
            </div>

            {errorMsg && (
              <div
                role="alert"
                className="mb-5 p-3.5 rounded-xl bg-[#FEE2E2] border border-[#FECACA] text-sm text-[#991B1B]"
              >
                {errorMsg}
              </div>
            )}

            <form onSubmit={handleSubmit} noValidate className="space-y-4">
              <div>
                <label
                  htmlFor="login-username"
                  className="block text-sm font-medium text-[#1F3A2C] mb-1.5"
                >
                  Username
                </label>
                <div className="relative">
                  <User
                    className="w-4 h-4 text-[#5E7B6A] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none"
                    aria-hidden="true"
                  />
                  <input
                    id="login-username"
                    type="text"
                    autoComplete="username"
                    value={username}
                    onChange={(e) => setUsername(e.target.value)}
                    placeholder="Masukkan username (mis. manager)"
                    className="w-full min-h-[46px] pl-10 pr-4 py-2.5 rounded-xl border border-[#CBE0D3] bg-[#FBFDFC] text-sm text-[#11241A] placeholder:text-[#86A191] focus:border-[#1B7A50] focus:bg-white focus:outline-none"
                  />
                </div>
              </div>

              <div>
                <label
                  htmlFor="login-password"
                  className="block text-sm font-medium text-[#1F3A2C] mb-1.5"
                >
                  Password
                </label>
                <div className="relative">
                  <Lock
                    className="w-4 h-4 text-[#5E7B6A] absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none"
                    aria-hidden="true"
                  />
                  <input
                    id="login-password"
                    type={showPassword ? 'text' : 'password'}
                    autoComplete="current-password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="Masukkan password"
                    className="w-full min-h-[46px] pl-10 pr-12 py-2.5 rounded-xl border border-[#CBE0D3] bg-[#FBFDFC] text-sm text-[#11241A] placeholder:text-[#86A191] focus:border-[#1B7A50] focus:bg-white focus:outline-none"
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword((v) => !v)}
                    aria-label={showPassword ? 'Sembunyikan password' : 'Tampilkan password'}
                    className="min-h-[44px] min-w-[44px] flex items-center justify-center absolute right-1 top-1/2 -translate-y-1/2 text-[#5E7B6A] hover:text-[#134E35] rounded-lg cursor-pointer"
                  >
                    {showPassword ? (
                      <EyeOff className="w-4 h-4" />
                    ) : (
                      <Eye className="w-4 h-4" />
                    )}
                  </button>
                </div>
              </div>

              <button
                type="submit"
                className="w-full min-h-[48px] mt-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] active:scale-[0.99] text-white font-semibold text-sm transition-all cursor-pointer"
              >
                Masuk
              </button>
            </form>
          </div>

          {/* Demo Credentials Helper (No free role picker) */}
          <div className="mt-5 bg-[#EDF6F0] border border-[#D5E6DC] rounded-2xl p-4 sm:p-5">
            <p className="text-xs font-semibold text-[#134E35] mb-2.5">
              Akun Demo Simulasi (Klik untuk mengisi form)
            </p>
            <div className="space-y-2">
              {DEMO_ACCOUNTS.map((acc) => {
                const isSelected = username.trim().toLowerCase() === acc.username;
                const isAdmin = acc.username === 'manager';
                return (
                  <button
                    key={acc.username}
                    type="button"
                    onClick={() => handleSelectDemo(acc.username, acc.password)}
                    className={`w-full text-left p-3 rounded-xl border transition-colors min-h-[44px] cursor-pointer ${
                      isSelected
                        ? 'bg-white border-[#1B7A50] shadow-xs'
                        : 'bg-white/75 border-[#D5E6DC] hover:bg-white'
                    }`}
                  >
                    <div className="flex items-center justify-between gap-2">
                      <span className="text-sm font-semibold text-[#11241A] flex items-center gap-1.5">
                        {isAdmin ? (
                          <ShieldCheck className="w-4 h-4 text-[#134E35]" aria-hidden="true" />
                        ) : (
                          <UserCheck className="w-4 h-4 text-[#1B7A50]" aria-hidden="true" />
                        )}
                        {acc.roleLabel}
                      </span>
                      <span className="text-xs font-mono text-[#134E35]">
                        {acc.username} / {acc.password}
                      </span>
                    </div>
                    <p className="text-xs text-[#546E5F] mt-1">{acc.scope}</p>
                  </button>
                );
              })}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
