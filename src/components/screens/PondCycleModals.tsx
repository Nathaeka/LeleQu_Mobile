import React, { useState } from 'react';
import {
  CheckCircle2,
  ClipboardCheck,
  History,
  Lock,
  PackageCheck,
  Sprout,
  XCircle,
} from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import {
  CultivationPeriod,
  HarvestType,
  PeriodStartRequest,
  Pond,
} from '../../types/lelequ';
import {
  canManagePonds,
  formatDateID,
  formatDateTimeID,
  formatNumber,
} from '../../utils/rbac';
import { ModalDrawer } from '../ui/ModalDrawer';
import { PeriodStatusLabel, PondStatusLabel } from '../ui/StatusText';

interface HarvestModalProps {
  open: boolean;
  pond: Pond | null;
  period: CultivationPeriod | null;
  onClose: () => void;
}

export function HarvestModal({ open, pond, period, onClose }: HarvestModalProps) {
  const { currentUser, recordHarvest } = useLeleQu();
  const [harvestType, setHarvestType] = useState<HarvestType>('Panen Sebagian');
  const [harvestDate, setHarvestDate] = useState('2026-11-16T10:00');
  const [fishCountStr, setFishCountStr] = useState('');
  const [weightKgStr, setWeightKgStr] = useState('100');
  const [notes, setNotes] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [confirmStep, setConfirmStep] = useState(false);

  if (!open || !pond || !period || !currentUser) return null;
  const isManager = canManagePonds(currentUser.role);

  const handleValidate = (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    const weightKg = Number(weightKgStr);
    if (Number.isNaN(weightKg) || weightKg <= 0) {
      setError('Berat panen (kg) wajib diisi dan lebih dari 0.');
      return;
    }
    if (fishCountStr.trim() !== '') {
      const fishCount = Number(fishCountStr);
      if (Number.isNaN(fishCount) || fishCount < 0) {
        setError('Jumlah ekor panen tidak valid.');
        return;
      }
    }
    setConfirmStep(true);
  };

  const handleConfirm = () => {
    const parsedFishCount =
      fishCountStr.trim() === '' ? null : Math.round(Number(fishCountStr));
    const res = recordHarvest({
      pondId: pond.id,
      periodId: period.id,
      harvestType,
      harvestDate,
      fishCount: parsedFishCount,
      weightKg: Number(weightKgStr),
      notes,
    });
    if (!res.success && res.error) {
      setError(res.error);
      setConfirmStep(false);
      return;
    }
    setConfirmStep(false);
    setFishCountStr('');
    setNotes('');
    onClose();
  };

  return (
    <ModalDrawer
      open={open}
      onClose={() => {
        setConfirmStep(false);
        setError(null);
        onClose();
      }}
      title={`Catat Panen — ${pond.name} (Periode ${period.periodNumber})`}
      subtitle="Hasil panen terintegrasi otomatis dengan stok tanpa pencatatan ganda"
    >
      {confirmStep ? (
        <div className="space-y-4">
          <div className="p-4 rounded-xl bg-[#EDF6F0] border border-[#CBE0D3] space-y-2 text-sm">
            <p className="font-bold text-[#134E35]">Konfirmasi Pencatatan Panen</p>
            <p className="text-[#11241A]">
              Jenis Panen: <span className="font-semibold">{harvestType}</span>
            </p>
            <p className="text-xs font-mono tabular-nums text-[#2A4938]">
              Berat Panen: {weightKgStr} kg · Jumlah Ekor:{' '}
              {fishCountStr.trim() ? `${formatNumber(Number(fishCountStr))} ekor` : 'Tidak dihitung'}
            </p>
            <p className="text-xs text-[#2A4938]">
              {harvestType === 'Panen Sebagian'
                ? 'Periode budidaya tetap aktif dan estimasi populasi/berat dikurangi sesuai hasil panen.'
                : isManager
                  ? 'Sebagai Manager, konfirmasi ini akan menutup Periode ini (Selesai) dan memindahkan kolam ke Pasca Panen.'
                  : 'Sebagai Pegawai, penutupan periode akan berstatus Menunggu Konfirmasi Manager sebelum periode ditutup.'}
            </p>
          </div>
          <div className="flex items-center justify-end gap-2">
            <button
              type="button"
              onClick={() => setConfirmStep(false)}
              className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F] cursor-pointer"
            >
              Periksa Ulang
            </button>
            <button
              type="button"
              onClick={handleConfirm}
              className="min-h-[44px] px-5 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold cursor-pointer"
            >
              Konfirmasi &amp; Simpan Panen
            </button>
          </div>
        </div>
      ) : (
        <form onSubmit={handleValidate} className="space-y-4">
          {error && (
            <div className="p-3 rounded-xl bg-[#FEE2E2] text-xs text-[#991B1B]">
              {error}
            </div>
          )}

          <div className="grid grid-cols-2 gap-2.5">
            {(['Panen Sebagian', 'Panen Seluruhnya'] as const).map((t) => (
              <button
                key={t}
                type="button"
                onClick={() => setHarvestType(t)}
                className={`min-h-[48px] px-3 py-2.5 rounded-xl border text-xs sm:text-sm font-semibold text-left cursor-pointer transition-colors ${
                  harvestType === t
                    ? 'border-[#134E35] bg-[#E9F5EE] text-[#134E35]'
                    : 'border-[#DCE8E0] bg-white text-[#546E5F]'
                }`}
              >
                <span className="block">{t}</span>
                <span className="block text-[11px] font-normal mt-0.5">
                  {t === 'Panen Sebagian'
                    ? 'Periode tetap aktif'
                    : 'Tutup siklus setelah konfirmasi'}
                </span>
              </button>
            ))}
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Tanggal &amp; Waktu Panen
              </label>
              <input
                type="datetime-local"
                required
                value={harvestDate}
                onChange={(e) => setHarvestDate(e.target.value)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono"
              />
            </div>
            <div>
              <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                Berat Panen (kg)
              </label>
              <input
                type="number"
                step="0.1"
                min={0.1}
                required
                value={weightKgStr}
                onChange={(e) => setWeightKgStr(e.target.value)}
                className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
              />
            </div>
          </div>

          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Jumlah Ekor (Opsional — kosongkan jika belum diketahui)
            </label>
            <input
              type="number"
              min={0}
              value={fishCountStr}
              onChange={(e) => setFishCountStr(e.target.value)}
              placeholder="Contoh: 850 (ikan mati dicatat terpisah di monitoring)"
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
            />
          </div>

          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Keterangan Panen
            </label>
            <textarea
              rows={2}
              value={notes}
              onChange={(e) => setNotes(e.target.value)}
              placeholder="Contoh: Panen sortir ukuran konsumsi untuk pengepul..."
              className="w-full px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
            />
          </div>

          <div className="flex items-center justify-end gap-2 pt-2">
            <button
              type="button"
              onClick={onClose}
              className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F] cursor-pointer"
            >
              Batal
            </button>
            <button
              type="submit"
              className="min-h-[44px] px-5 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold cursor-pointer"
            >
              Lanjutkan Konfirmasi
            </button>
          </div>
        </form>
      )}
    </ModalDrawer>
  );
}

interface StartPeriodModalProps {
  open: boolean;
  pond: Pond | null;
  nextPeriodNumber: number;
  isManager: boolean;
  onClose: () => void;
}

export function StartPeriodModal({
  open,
  pond,
  nextPeriodNumber,
  isManager,
  onClose,
}: StartPeriodModalProps) {
  const { submitPeriodRequest, createDirectPeriod } = useLeleQu();
  const [seedCount, setSeedCount] = useState('4500');
  const [initialWeightKg, setInitialWeightKg] = useState('45');
  const [plannedDate, setPlannedDate] = useState('2026-11-20');
  const [seedSource, setSeedSource] = useState('');
  const [confirmImmediately, setConfirmImmediately] = useState(false);
  const [notes, setNotes] = useState('');
  const [error, setError] = useState<string | null>(null);

  if (!open || !pond) return null;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    const payload = {
      pondId: pond.id,
      seedCount: Number(seedCount),
      initialWeightKg: Number(initialWeightKg),
      plannedStockingDate: plannedDate,
      seedSource,
      notes,
    };
    const res = isManager
      ? createDirectPeriod({ ...payload, confirmImmediately })
      : submitPeriodRequest(payload);
    if (!res.success && res.error) {
      setError(res.error);
      return;
    }
    setSeedSource('');
    setNotes('');
    onClose();
  };

  return (
    <ModalDrawer
      open={open}
      onClose={() => {
        setError(null);
        onClose();
      }}
      title={
        isManager
          ? `Mulai Periode ${nextPeriodNumber} — ${pond.name}`
          : `Ajukan Periode ${nextPeriodNumber} — ${pond.name}`
      }
      subtitle={
        isManager
          ? 'Buat periode budidaya baru secara langsung untuk kolam ini'
          : 'Kirim pengajuan periode baru ke Admin / Manager untuk disetujui'
      }
    >
      <form onSubmit={handleSubmit} className="space-y-4">
        {error && (
          <div className="p-3 rounded-xl bg-[#FEE2E2] text-xs text-[#991B1B]">
            {error}
          </div>
        )}

        <div className="p-3.5 rounded-xl bg-[#F6FAF7] border border-[#DCE8E0] text-xs text-[#2A4938]">
          Nomor periode otomatis: <span className="font-bold">Periode {nextPeriodNumber}</span> · Status kolam saat ini: <span className="font-semibold">{pond.operationalStatus}</span>
        </div>

        <div className="grid grid-cols-2 gap-3">
          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Jumlah Bibit (ekor)
            </label>
            <input
              type="number"
              min={1}
              required
              value={seedCount}
              onChange={(e) => setSeedCount(e.target.value)}
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Est. Berat Bibit Awal (kg)
            </label>
            <input
              type="number"
              step="0.1"
              min={1}
              required
              value={initialWeightKg}
              onChange={(e) => setInitialWeightKg(e.target.value)}
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
            />
          </div>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Tanggal Rencana Penebaran
            </label>
            <input
              type="date"
              required
              value={plannedDate}
              onChange={(e) => setPlannedDate(e.target.value)}
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Sumber Bibit
            </label>
            <input
              type="text"
              required
              value={seedSource}
              onChange={(e) => setSeedSource(e.target.value)}
              placeholder="Contoh: Pembenihan Mitra Subang"
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
            />
          </div>
        </div>

        {isManager && (
          <label className="flex items-start gap-2.5 p-3 rounded-xl border border-[#DCE8E0] bg-[#F8FBF9] cursor-pointer">
            <input
              type="checkbox"
              checked={confirmImmediately}
              onChange={(e) => setConfirmImmediately(e.target.checked)}
              className="mt-0.5 accent-[#134E35]"
            />
            <span className="text-xs text-[#11241A]">
              <span className="font-semibold block">
                Langsung konfirmasi penebaran sekarang
              </span>
              Jika dicentang, periode langsung berstatus Pembesaran (Aktif). Jika tidak, berstatus Menunggu Penebaran.
            </span>
          </label>
        )}

        <div>
          <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
            Catatan Persiapan / Keterangan
          </label>
          <textarea
            rows={2}
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
            placeholder="Kesiapan air kolam, ukuran bibit, atau catatan khusus..."
            className="w-full px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
          />
        </div>

        <div className="flex items-center justify-end gap-2 pt-2">
          <button
            type="button"
            onClick={onClose}
            className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F] cursor-pointer"
          >
            Batal
          </button>
          <button
            type="submit"
            className="min-h-[44px] px-5 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold cursor-pointer"
          >
            {isManager ? 'Buat Periode Baru' : 'Kirim Pengajuan'}
          </button>
        </div>
      </form>
    </ModalDrawer>
  );
}

interface ReviewRequestModalProps {
  request: PeriodStartRequest | null;
  onClose: () => void;
}

export function ReviewRequestModal({ request, onClose }: ReviewRequestModalProps) {
  const { reviewPeriodRequest } = useLeleQu();
  const [reviewNote, setReviewNote] = useState('');
  const [error, setError] = useState<string | null>(null);

  if (!request) return null;

  const handleDecision = (approve: boolean) => {
    setError(null);
    const res = reviewPeriodRequest(request.id, approve, reviewNote);
    if (!res.success && res.error) {
      setError(res.error);
      return;
    }
    setReviewNote('');
    onClose();
  };

  return (
    <ModalDrawer
      open={Boolean(request)}
      onClose={onClose}
      title={`Tinjau Pengajuan Periode ${request.proposedPeriodNumber} — ${request.pondName}`}
      subtitle={`Diajukan oleh ${request.requestedBy} pada ${formatDateTimeID(request.requestedAt)}`}
    >
      <div className="space-y-4">
        {error && (
          <div className="p-3 rounded-xl bg-[#FEE2E2] text-xs text-[#991B1B]">
            {error}
          </div>
        )}
        <div className="p-4 rounded-xl bg-[#F6FAF7] border border-[#DCE8E0] space-y-2 text-xs">
          <p className="text-[#11241A]">
            Jumlah Bibit Diajukan:{' '}
            <span className="font-bold font-mono tabular-nums">
              {formatNumber(request.seedCount)} ekor (~{request.initialWeightKg} kg)
            </span>
          </p>
          <p className="text-[#11241A]">
            Rencana Penebaran:{' '}
            <span className="font-semibold font-mono">
              {formatDateID(request.plannedStockingDate)}
            </span>
          </p>
          <p className="text-[#11241A]">
            Sumber Bibit: <span className="font-semibold">{request.seedSource}</span>
          </p>
          <p className="text-[#546E5F]">Catatan Pegawai: {request.notes}</p>
        </div>

        <div>
          <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
            Catatan Persetujuan / Penolakan Manager
          </label>
          <textarea
            rows={2}
            value={reviewNote}
            onChange={(e) => setReviewNote(e.target.value)}
            placeholder="Catatan untuk petugas kolam..."
            className="w-full px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
          />
        </div>

        <div className="flex flex-wrap items-center justify-end gap-2 pt-1">
          <button
            type="button"
            onClick={() => handleDecision(false)}
            className="min-h-[44px] px-4 py-2 rounded-xl border border-[#FCA5A5] bg-[#FEF2F2] text-[#991B1B] text-sm font-semibold inline-flex items-center gap-1.5 cursor-pointer"
          >
            <XCircle className="w-4 h-4" />
            Tolak Pengajuan
          </button>
          <button
            type="button"
            onClick={() => handleDecision(true)}
            className="min-h-[44px] px-5 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold inline-flex items-center gap-1.5 cursor-pointer"
          >
            <CheckCircle2 className="w-4 h-4" />
            Setujui (Menunggu Penebaran)
          </button>
        </div>
      </div>
    </ModalDrawer>
  );
}

interface ConfirmStockingModalProps {
  period: CultivationPeriod | null;
  onClose: () => void;
}

export function ConfirmStockingModal({ period, onClose }: ConfirmStockingModalProps) {
  const { confirmPeriodStocking } = useLeleQu();
  const [actualDate, setActualDate] = useState(
    period?.plannedStockingDate || '2026-11-16'
  );
  const [seedCount, setSeedCount] = useState(String(period?.initialSeedCount ?? 4000));
  const [weightKg, setWeightKg] = useState('42');
  const [seedSource, setSeedSource] = useState(period?.seedSource ?? '');
  const [notes, setNotes] = useState('');
  const [error, setError] = useState<string | null>(null);

  if (!period) return null;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    const res = confirmPeriodStocking({
      periodId: period.id,
      actualStockingDate: actualDate,
      actualSeedCount: Number(seedCount),
      actualInitialWeightKg: Number(weightKg),
      seedSource,
      notes,
    });
    if (!res.success && res.error) {
      setError(res.error);
      return;
    }
    onClose();
  };

  return (
    <ModalDrawer
      open={Boolean(period)}
      onClose={onClose}
      title={`Konfirmasi Penebaran — ${period.pondName} (Periode ${period.periodNumber})`}
      subtitle="Setelah penebaran dikonfirmasi, periode berubah menjadi Aktif (Pembesaran)"
    >
      <form onSubmit={handleSubmit} className="space-y-4">
        {error && (
          <div className="p-3 rounded-xl bg-[#FEE2E2] text-xs text-[#991B1B]">
            {error}
          </div>
        )}
        <div className="grid grid-cols-2 gap-3">
          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Jumlah Bibit Aktual (ekor)
            </label>
            <input
              type="number"
              min={1}
              required
              value={seedCount}
              onChange={(e) => setSeedCount(e.target.value)}
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Berat Tebar Awal (kg)
            </label>
            <input
              type="number"
              step="0.1"
              min={0.5}
              required
              value={weightKg}
              onChange={(e) => setWeightKg(e.target.value)}
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
            />
          </div>
        </div>
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Tanggal Penebaran Aktual
            </label>
            <input
              type="date"
              required
              value={actualDate}
              onChange={(e) => setActualDate(e.target.value)}
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono"
            />
          </div>
          <div>
            <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
              Sumber Bibit
            </label>
            <input
              type="text"
              required
              value={seedSource}
              onChange={(e) => setSeedSource(e.target.value)}
              className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
            />
          </div>
        </div>
        <div>
          <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
            Catatan Penebaran
          </label>
          <input
            type="text"
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
            placeholder="Contoh: Bibit sehat seragam, aklimatisasi 20 menit"
            className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
          />
        </div>
        <div className="flex items-center justify-end gap-2 pt-2">
          <button
            type="button"
            onClick={onClose}
            className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F] cursor-pointer"
          >
            Batal
          </button>
          <button
            type="submit"
            className="min-h-[44px] px-5 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold inline-flex items-center gap-1.5 cursor-pointer"
          >
            <Sprout className="w-4 h-4" />
            Konfirmasi &amp; Aktifkan Periode
          </button>
        </div>
      </form>
    </ModalDrawer>
  );
}

interface PeriodDetailModalProps {
  period: CultivationPeriod | null;
  onClose: () => void;
}

export function PeriodDetailModal({ period, onClose }: PeriodDetailModalProps) {
  const {
    currentUser,
    monitoringLogs,
    harvestRecords,
    activityLogs,
    confirmHarvestRecord,
    correctCompletedPeriod,
  } = useLeleQu();

  const [correctionOpen, setCorrectionOpen] = useState(false);
  const [reason, setReason] = useState('');
  const [corrWeight, setCorrWeight] = useState(
    String(period?.totalHarvestedWeightKg ?? 0)
  );
  const [corrFish, setCorrFish] = useState(
    String(period?.totalHarvestedFishCount ?? 0)
  );
  const [corrMort, setCorrMort] = useState(
    String(period?.totalMortalityCount ?? 0)
  );
  const [corrNotes, setCorrNotes] = useState(period?.harvestNotes ?? '');
  const [error, setError] = useState<string | null>(null);

  if (!period || !currentUser) return null;
  const isManager = canManagePonds(currentUser.role);
  const isCompleted = period.status === 'Selesai';

  const periodLogs = monitoringLogs.filter((l) => l.periodId === period.id);
  const periodHarvests = harvestRecords.filter((h) => h.periodId === period.id);
  const periodActivities = activityLogs.filter((a) => a.periodId === period.id);

  const handleSaveCorrection = (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    const res = correctCompletedPeriod({
      periodId: period.id,
      reason,
      totalHarvestedWeightKg: Number(corrWeight),
      totalHarvestedFishCount: Number(corrFish),
      totalMortalityCount: Number(corrMort),
      harvestNotes: corrNotes,
    });
    if (!res.success && res.error) {
      setError(res.error);
      return;
    }
    setCorrectionOpen(false);
    setReason('');
  };

  return (
    <ModalDrawer
      open={Boolean(period)}
      onClose={() => {
        setCorrectionOpen(false);
        setError(null);
        onClose();
      }}
      title={`Detail Periode ${period.periodNumber} — ${period.pondName}`}
      subtitle={
        isCompleted
          ? 'Periode telah selesai (Read-Only kecuali koreksi khusus Manager)'
          : 'Ringkasan siklus budidaya, panen, monitoring, dan aktivitas terkait'
      }
      maxWidthClass="sm:max-w-2xl"
    >
      <div className="space-y-5">
        <div className="flex flex-wrap items-center justify-between gap-2 pb-3 border-b border-[#E9F2EC]">
          <div className="flex items-center gap-2">
            <PeriodStatusLabel status={period.status} />
            {isCompleted && (
              <span className="inline-flex items-center gap-1 text-xs font-medium text-[#546E5F]">
                <Lock className="w-3.5 h-3.5" />
                Read-Only
              </span>
            )}
          </div>
          {isCompleted && isManager && !correctionOpen && (
            <button
              type="button"
              onClick={() => {
                setCorrWeight(String(period.totalHarvestedWeightKg));
                setCorrFish(String(period.totalHarvestedFishCount));
                setCorrMort(String(period.totalMortalityCount));
                setCorrNotes(period.harvestNotes);
                setCorrectionOpen(true);
              }}
              className="min-h-[38px] px-3 py-1.5 rounded-xl border border-[#CBE0D3] bg-[#F6FAF7] hover:bg-[#E9F5EE] text-xs font-semibold text-[#134E35] cursor-pointer"
            >
              Koreksi Data Historis (Manager)
            </button>
          )}
        </div>

        {/* Summary Grid */}
        <div className="grid grid-cols-2 sm:grid-cols-3 gap-3 text-xs">
          <div className="p-3 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
            <p className="text-[#546E5F]">Mulai &amp; Selesai</p>
            <p className="font-semibold text-[#11241A] mt-1 font-mono">
              {period.startDate ? formatDateID(period.startDate) : 'Belum tebar'}
              {period.endDate ? ` – ${formatDateID(period.endDate)}` : ' (Berjalan)'}
            </p>
          </div>
          <div className="p-3 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
            <p className="text-[#546E5F]">Bibit Awal</p>
            <p className="font-bold text-[#11241A] mt-1 font-mono tabular-nums">
              {formatNumber(period.initialSeedCount)} ekor
            </p>
            <p className="text-[11px] text-[#546E5F] truncate">{period.seedSource}</p>
          </div>
          <div className="p-3 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
            <p className="text-[#546E5F]">Total Hasil Panen</p>
            <p className="font-bold text-[#134E35] mt-1 font-mono tabular-nums">
              {formatNumber(period.totalHarvestedWeightKg)} kg
            </p>
            <p className="text-[11px] text-[#546E5F] font-mono tabular-nums">
              {formatNumber(period.totalHarvestedFishCount)} ekor tercatat
            </p>
          </div>
          <div className="p-3 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
            <p className="text-[#546E5F]">Mortalitas (Terpisah)</p>
            <p className="font-bold text-[#B45309] mt-1 font-mono tabular-nums">
              {formatNumber(period.totalMortalityCount)} ekor
            </p>
          </div>
          {!isCompleted && (
            <>
              <div className="p-3 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
                <p className="text-[#546E5F]">Est. Populasi Aktif</p>
                <p className="font-bold text-[#11241A] mt-1 font-mono tabular-nums">
                  ~{formatNumber(period.estimatedFishCount)} ekor
                </p>
              </div>
              <div className="p-3 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
                <p className="text-[#546E5F]">Est. Berat Aktif</p>
                <p className="font-bold text-[#134E35] mt-1 font-mono tabular-nums">
                  ~{formatNumber(period.estimatedWeightKg)} kg
                </p>
              </div>
            </>
          )}
        </div>

        {/* Manager Historical Correction Form */}
        {correctionOpen && isCompleted && isManager && (
          <form
            onSubmit={handleSaveCorrection}
            className="p-4 rounded-2xl bg-[#FFFBEB] border border-[#FDE68A] space-y-3"
          >
            <p className="text-xs font-bold text-[#92400E]">
              Koreksi Data Historis Periode Selesai (Wajib Alasan Audit)
            </p>
            {error && (
              <div className="p-2.5 rounded-lg bg-[#FEE2E2] text-xs text-[#991B1B]">
                {error}
              </div>
            )}
            <div>
              <label className="block text-xs font-medium text-[#78350F] mb-1">
                Alasan Perubahan (Wajib)
              </label>
              <input
                type="text"
                required
                value={reason}
                onChange={(e) => setReason(e.target.value)}
                placeholder="Contoh: Penyesuaian nota timbang akhir panen Periode 1"
                className="w-full min-h-[40px] px-3 py-1.5 rounded-xl border border-[#FCD34D] bg-white text-xs"
              />
            </div>
            <div className="grid grid-cols-3 gap-2.5">
              <div>
                <label className="block text-[11px] text-[#78350F] mb-1">
                  Total Panen (kg)
                </label>
                <input
                  type="number"
                  step="0.1"
                  min={0}
                  value={corrWeight}
                  onChange={(e) => setCorrWeight(e.target.value)}
                  className="w-full min-h-[38px] px-2.5 py-1 rounded-lg border border-[#FCD34D] bg-white text-xs font-mono"
                />
              </div>
              <div>
                <label className="block text-[11px] text-[#78350F] mb-1">
                  Panen (ekor)
                </label>
                <input
                  type="number"
                  min={0}
                  value={corrFish}
                  onChange={(e) => setCorrFish(e.target.value)}
                  className="w-full min-h-[38px] px-2.5 py-1 rounded-lg border border-[#FCD34D] bg-white text-xs font-mono"
                />
              </div>
              <div>
                <label className="block text-[11px] text-[#78350F] mb-1">
                  Mortalitas (ekor)
                </label>
                <input
                  type="number"
                  min={0}
                  value={corrMort}
                  onChange={(e) => setCorrMort(e.target.value)}
                  className="w-full min-h-[38px] px-2.5 py-1 rounded-lg border border-[#FCD34D] bg-white text-xs font-mono"
                />
              </div>
            </div>
            <div>
              <label className="block text-[11px] text-[#78350F] mb-1">
                Catatan Ringkasan Panen
              </label>
              <input
                type="text"
                value={corrNotes}
                onChange={(e) => setCorrNotes(e.target.value)}
                className="w-full min-h-[38px] px-2.5 py-1 rounded-lg border border-[#FCD34D] bg-white text-xs"
              />
            </div>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setCorrectionOpen(false)}
                className="min-h-[36px] px-3 py-1 rounded-lg border border-[#FCD34D] text-xs font-medium text-[#78350F] cursor-pointer"
              >
                Batal
              </button>
              <button
                type="submit"
                className="min-h-[36px] px-4 py-1 rounded-lg bg-[#92400E] text-white text-xs font-semibold cursor-pointer"
              >
                Simpan Koreksi Historis
              </button>
            </div>
          </form>
        )}

        {/* Historical Corrections Audit Trail */}
        {period.historicalCorrections && period.historicalCorrections.length > 0 && (
          <div className="space-y-2">
            <h4 className="text-xs font-bold text-[#11241A] flex items-center gap-1.5">
              <History className="w-3.5 h-3.5 text-[#B45309]" />
              Riwayat Koreksi Historis
            </h4>
            <div className="space-y-1.5">
              {period.historicalCorrections.map((c) => (
                <div
                  key={c.id}
                  className="p-2.5 rounded-xl bg-[#FFFBEB] border border-[#FDE68A] text-xs"
                >
                  <p className="font-semibold text-[#92400E]">Alasan: {c.reason}</p>
                  <p className="text-[#78350F] mt-0.5">{c.summary}</p>
                  <p className="text-[11px] text-[#92400E]/80 mt-0.5">
                    Oleh {c.correctedBy} · {formatDateTimeID(c.correctedAt)}
                  </p>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* Harvest History */}
        <div className="space-y-2">
          <h4 className="text-xs font-bold text-[#11241A] flex items-center gap-1.5">
            <PackageCheck className="w-4 h-4 text-[#134E35]" />
            Riwayat Panen Periode {period.periodNumber} ({periodHarvests.length})
          </h4>
          {periodHarvests.length === 0 ? (
            <p className="text-xs text-[#546E5F]">Belum ada catatan panen pada periode ini.</p>
          ) : (
            <div className="divide-y divide-[#E9F2EC] border border-[#DCE8E0] rounded-xl">
              {periodHarvests.map((h) => (
                <div key={h.id} className="p-3 space-y-1 text-xs">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="font-semibold text-[#11241A]">
                      {h.harvestType} · {h.weightKg} kg
                      {h.fishCount !== null ? ` (${formatNumber(h.fishCount)} ekor)` : ''}
                    </span>
                    <span
                      className={`px-2 py-0.5 rounded text-[11px] font-medium ${
                        h.confirmationStatus === 'Dikonfirmasi'
                          ? 'bg-[#DCFCE7] text-[#14532D]'
                          : 'bg-[#FEF3C7] text-[#92400E]'
                      }`}
                    >
                      {h.confirmationStatus}
                    </span>
                  </div>
                  <p className="text-[#546E5F]">
                    {formatDateTimeID(h.harvestDate)} · Petugas: {h.officerName}
                  </p>
                  <p className="text-[#546E5F]">{h.notes}</p>
                  {isManager && h.confirmationStatus === 'Menunggu Konfirmasi' && (
                    <div className="pt-1">
                      <button
                        type="button"
                        onClick={() => confirmHarvestRecord(h.id)}
                        className="min-h-[34px] px-3 py-1 rounded-lg bg-[#134E35] text-white text-xs font-semibold cursor-pointer"
                      >
                        Konfirmasi Panen &amp; Tutup Periode
                      </button>
                    </div>
                  )}
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Monitoring History */}
        <div className="space-y-2">
          <h4 className="text-xs font-bold text-[#11241A] flex items-center gap-1.5">
            <ClipboardCheck className="w-4 h-4 text-[#134E35]" />
            Riwayat Monitoring Periode {period.periodNumber} ({periodLogs.length})
          </h4>
          {periodLogs.length === 0 ? (
            <p className="text-xs text-[#546E5F]">Belum ada catatan monitoring pada periode ini.</p>
          ) : (
            <div className="divide-y divide-[#E9F2EC] border border-[#DCE8E0] rounded-xl">
              {periodLogs.map((log) => (
                <div key={log.id} className="p-3 space-y-1 text-xs">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <PondStatusLabel status={log.statusResult} />
                    <span className="font-mono text-[#546E5F]">
                      {formatDateTimeID(log.recordedAt)} · {log.recordedBy}
                    </span>
                  </div>
                  <p className="font-mono tabular-nums text-[#2A4938]">
                    Suhu {log.tempC}°C · pH {log.ph.toFixed(1)} · Air: {log.waterCondition} · Mati {log.mortalityCount} ekor
                  </p>
                  <p className="text-[#546E5F]">{log.notes}</p>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Related Activities */}
        {periodActivities.length > 0 && (
          <div className="space-y-2">
            <h4 className="text-xs font-bold text-[#11241A]">
              Aktivitas Terkait ({periodActivities.length})
            </h4>
            <div className="divide-y divide-[#E9F2EC] border border-[#DCE8E0] rounded-xl">
              {periodActivities.slice(0, 5).map((act) => (
                <div key={act.id} className="p-2.5 text-xs">
                  <p className="font-semibold text-[#11241A]">{act.action}</p>
                  <p className="text-[#546E5F]">{act.detail}</p>
                  <p className="text-[11px] text-[#6B8576] mt-0.5">
                    {act.actorName} · {formatDateTimeID(act.timestamp)}
                  </p>
                </div>
              ))}
            </div>
          </div>
        )}
      </div>
    </ModalDrawer>
  );
}
