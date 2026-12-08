import React, { useMemo, useState } from 'react';
import {
  ArrowLeft,
  Calendar,
  CheckCircle2,
  ClipboardList,
  Droplets,
  Edit3,
  PackageCheck,
  Plus,
  Search,
  Sprout,
  Trash2,
  Waves,
} from 'lucide-react';
import { useLeleQu } from '../../context/LeleQuContext';
import {
  CultivationPeriod,
  FishHealthStatus,
  FishStage,
  MonitoringLog,
  PeriodStartRequest,
  Pond,
  PondOperationalStatus,
  PondStatus,
  PondType,
  WaterQuality,
} from '../../types/lelequ';
import {
  canManagePonds,
  formatDateID,
  formatDateTimeID,
  formatNumber,
  getVisiblePonds,
} from '../../utils/rbac';
import { EmptyState } from '../ui/EmptyState';
import { ModalDrawer } from '../ui/ModalDrawer';
import {
  PeriodStatusLabel,
  PondOperationalStatusLabel,
  PondStatusLabel,
} from '../ui/StatusText';
import {
  ConfirmStockingModal,
  HarvestModal,
  PeriodDetailModal,
  ReviewRequestModal,
  StartPeriodModal,
} from './PondCycleModals';

function computeCultureDays(stockingDate: string | null): number {
  if (!stockingDate) return 0;
  const start = new Date(stockingDate);
  if (Number.isNaN(start.getTime())) return 0;
  const diffMs = new Date('2026-11-16').getTime() - start.getTime();
  return Math.max(0, Math.floor(diffMs / (1000 * 60 * 60 * 24)));
}

function toDatetimeLocalValue(iso: string): string {
  if (!iso) return '2026-11-16T08:00';
  return iso.slice(0, 16);
}

export function MonitoringScreen() {
  const {
    currentUser,
    ponds,
    periods,
    harvestRecords,
    periodRequests,
    monitoringLogs,
    users,
    selectedPondId,
    setSelectedPondId,
    addPond,
    updatePond,
    deletePond,
    updatePondOperationalStatus,
    addMonitoringLog,
    updateMonitoringLog,
    deleteMonitoringLog,
    confirmHarvestRecord,
    updateActivePeriodStatus,
  } = useLeleQu();

  const [statusFilter, setStatusFilter] = useState<'Semua' | PondStatus>('Semua');
  const [opFilter, setOpFilter] = useState<'Semua' | PondOperationalStatus>('Semua');
  const [searchQuery, setSearchQuery] = useState('');

  // Pond Add/Edit/Delete modal state
  const [pondModalOpen, setPondModalOpen] = useState(false);
  const [editingPond, setEditingPond] = useState<Pond | null>(null);
  const [confirmDeletePond, setConfirmDeletePond] = useState<Pond | null>(null);

  // Monitoring Add/Edit/Delete modal state
  const [monitoringModalOpen, setMonitoringModalOpen] = useState(false);
  const [editingLog, setEditingLog] = useState<MonitoringLog | null>(null);
  const [confirmDeleteLog, setConfirmDeleteLog] = useState<MonitoringLog | null>(null);
  const [confirmSaveOpen, setConfirmSaveOpen] = useState(false);

  // Cycle Modals state
  const [harvestModalTarget, setHarvestModalTarget] = useState<{
    pond: Pond;
    period: CultivationPeriod;
  } | null>(null);
  const [startPeriodPond, setStartPeriodPond] = useState<Pond | null>(null);
  const [reviewingRequest, setReviewingRequest] = useState<PeriodStartRequest | null>(null);
  const [confirmStockingPeriod, setConfirmStockingPeriod] =
    useState<CultivationPeriod | null>(null);
  const [detailPeriodId, setDetailPeriodId] = useState<string | null>(null);

  const [formError, setFormError] = useState<string | null>(null);

  // Add/Edit Pond form state
  const [pondCode, setPondCode] = useState('');
  const [pondName, setPondName] = useState('');
  const [pondType, setPondType] = useState<PondType>('Bioflok');
  const [pondLocation, setPondLocation] = useState('');
  const [pondStockingDate, setPondStockingDate] = useState('2026-11-01');
  const [pondCapacityKg, setPondCapacityKg] = useState('700');
  const [pondCapacity, setPondCapacity] = useState('5000');
  const [pondInitialSeed, setPondInitialSeed] = useState('4500');
  const [pondPopulation, setPondPopulation] = useState('4500');
  const [pondWeightKg, setPondWeightKg] = useState('350');
  const [pondAvgWeight, setPondAvgWeight] = useState('80');
  const [pondStage, setPondStage] = useState<FishStage>('Pembesaran');
  const [pondOpStatus, setPondOpStatus] = useState<PondOperationalStatus>('Aktif');

  // Monitoring form state (NO DO / Ammonia!)
  const [formPondId, setFormPondId] = useState('');
  const [recordedAt, setRecordedAt] = useState('2026-11-16T08:00');
  const [tempVal, setTempVal] = useState('28.5');
  const [phVal, setPhVal] = useState('7.2');
  const [waterCond, setWaterCond] = useState<WaterQuality['clarity']>('Jernih Hijau');
  const [waterCleanliness, setWaterCleanliness] =
    useState<WaterQuality['cleanliness']>('Bersih');
  const [fishActivity, setFishActivity] =
    useState<FishHealthStatus['activity']>('Aktif Merata');
  const [fishAppetite, setFishAppetite] =
    useState<FishHealthStatus['appetite']>('Sangat Baik');
  const [feedResponse, setFeedResponse] =
    useState<FishHealthStatus['feedResponse']>('Responsif Cepat');
  const [physicalCond, setPhysicalCond] =
    useState<FishHealthStatus['physicalCondition']>('Sehat & Mulus');
  const [symptoms, setSymptoms] = useState('');
  const [suspectedIssue, setSuspectedIssue] = useState('');
  const [mortalityCount, setMortalityCount] = useState('0');
  const [feedGivenKg, setFeedGivenKg] = useState('10');
  const [statusResult, setStatusResult] = useState<PondStatus>('Normal');
  const [inspectNotes, setInspectNotes] = useState('');

  if (!currentUser) return null;

  const isAdmin = canManagePonds(currentUser.role);
  const visiblePonds = getVisiblePonds(currentUser, ponds);
  const visiblePondIds = new Set(visiblePonds.map((p) => p.id));

  const getActivePeriod = (pondId: string): CultivationPeriod | undefined =>
    periods.find((per) => per.pondId === pondId && per.status !== 'Selesai');

  const getPondPeriods = (pondId: string): CultivationPeriod[] =>
    periods
      .filter((per) => per.pondId === pondId)
      .sort((a, b) => b.periodNumber - a.periodNumber);

  const getNextPeriodNum = (pondId: string): number => {
    const pondPeriods = periods.filter((per) => per.pondId === pondId);
    if (pondPeriods.length === 0) return 1;
    return Math.max(...pondPeriods.map((per) => per.periodNumber)) + 1;
  };

  // Top summary counts
  const activeOperationalPonds = visiblePonds.filter(
    (p) => p.operationalStatus === 'Aktif'
  ).length;
  const normalPondsCount = visiblePonds.filter((p) => p.status === 'Normal').length;
  const attentionPondsCount = visiblePonds.filter((p) => p.status !== 'Normal').length;
  const totalEstPopulation = visiblePonds.reduce((sum, p) => sum + p.population, 0);
  const totalEstWeightKg = visiblePonds.reduce((sum, p) => sum + p.estimatedWeightKg, 0);

  const pendingRequests = periodRequests.filter(
    (r) => r.status === 'Menunggu Persetujuan' && visiblePondIds.has(r.pondId)
  );
  const pendingHarvests = harvestRecords.filter(
    (h) => h.confirmationStatus === 'Menunggu Konfirmasi' && visiblePondIds.has(h.pondId)
  );

  const filteredPonds = useMemo(() => {
    return visiblePonds.filter((p) => {
      const matchesStatus = statusFilter === 'Semua' || p.status === statusFilter;
      const matchesOp =
        opFilter === 'Semua' || p.operationalStatus === opFilter;
      const q = searchQuery.trim().toLowerCase();
      const matchesSearch =
        !q ||
        p.name.toLowerCase().includes(q) ||
        p.code.toLowerCase().includes(q) ||
        p.location.toLowerCase().includes(q) ||
        p.operationalStatus.toLowerCase().includes(q);
      return matchesStatus && matchesOp && matchesSearch;
    });
  }, [visiblePonds, statusFilter, opFilter, searchQuery]);

  const activePondDetail = selectedPondId
    ? visiblePonds.find((p) => p.id === selectedPondId) ?? null
    : null;

  const detailPeriodObj = detailPeriodId
    ? periods.find((p) => p.id === detailPeriodId) ?? null
    : null;

  const openAddPondModal = () => {
    setEditingPond(null);
    setFormError(null);
    setPondCode(`KLM-${String.fromCharCode(65 + ponds.length)}`);
    setPondName('');
    setPondType('Bioflok');
    setPondLocation('Sektor Utara');
    setPondStockingDate('2026-11-16');
    setPondCapacityKg('700');
    setPondCapacity('5000');
    setPondInitialSeed('4500');
    setPondPopulation('4500');
    setPondWeightKg('200');
    setPondAvgWeight('45');
    setPondStage('Pembesaran');
    setPondOpStatus('Aktif');
    setPondModalOpen(true);
  };

  const openEditPondModal = (pond: Pond) => {
    setEditingPond(pond);
    setFormError(null);
    setPondCode(pond.code);
    setPondName(pond.name);
    setPondType(pond.type);
    setPondLocation(pond.location);
    setPondStockingDate(pond.stockingDate);
    setPondCapacityKg(String(pond.capacityKg));
    setPondCapacity(String(pond.capacity));
    setPondInitialSeed(String(pond.initialSeedCount));
    setPondPopulation(String(pond.population));
    setPondWeightKg(String(pond.estimatedWeightKg));
    setPondAvgWeight(String(pond.avgWeightGrams));
    setPondStage(pond.fishStage);
    setPondOpStatus(pond.operationalStatus);
    setPondModalOpen(true);
  };

  const handleSavePond = (e: React.FormEvent) => {
    e.preventDefault();
    setFormError(null);
    const capacityKg = Number(pondCapacityKg);
    const capacity = Number(pondCapacity);
    const initialSeedCount = Number(pondInitialSeed);
    const population = Number(pondPopulation);
    const estimatedWeightKg = Number(pondWeightKg);
    const avgWeightGrams = Number(pondAvgWeight);

    if (!pondName.trim() || !pondCode.trim()) {
      setFormError('Kode dan nama kolam wajib diisi.');
      return;
    }
    if (capacityKg <= 0 || capacity <= 0) {
      setFormError('Kapasitas maksimal (kg dan ekor) harus lebih dari 0.');
      return;
    }

    const payload = {
      code: pondCode,
      name: pondName,
      type: pondType,
      location: pondLocation,
      stockingDate: pondStockingDate,
      capacityKg,
      capacity,
      initialSeedCount,
      population,
      estimatedWeightKg,
      avgWeightGrams,
      fishStage: pondStage,
      operationalStatus: pondOpStatus,
    };

    const res = editingPond
      ? updatePond(editingPond.id, payload)
      : addPond(payload);

    if (!res.success && res.error) {
      setFormError(res.error);
      return;
    }
    setPondModalOpen(false);
  };

  const openAddMonitoringModal = (defaultPond?: Pond) => {
    const stockedPond =
      defaultPond ??
      visiblePonds.find((p) => {
        const per = getActivePeriod(p.id);
        return (
          per &&
          per.status !== 'Menunggu Penebaran' &&
          per.status !== 'Persiapan'
        );
      }) ??
      visiblePonds[0];
    if (!stockedPond) return;
    setEditingLog(null);
    setFormError(null);
    setConfirmSaveOpen(false);
    setFormPondId(stockedPond.id);
    setRecordedAt('2026-11-16T08:00');
    setTempVal(String(stockedPond.waterQuality.tempC));
    setPhVal(String(stockedPond.waterQuality.ph));
    setWaterCond(stockedPond.waterQuality.clarity);
    setWaterCleanliness(stockedPond.waterQuality.cleanliness);
    setFishActivity(stockedPond.fishHealth.activity);
    setFishAppetite(stockedPond.fishHealth.appetite);
    setFeedResponse(stockedPond.fishHealth.feedResponse);
    setPhysicalCond(stockedPond.fishHealth.physicalCondition);
    setSymptoms('');
    setSuspectedIssue('');
    setMortalityCount('0');
    setFeedGivenKg('10');
    setStatusResult(stockedPond.status);
    setInspectNotes('');
    setMonitoringModalOpen(true);
  };

  const openEditMonitoringModal = (log: MonitoringLog) => {
    setEditingLog(log);
    setFormError(null);
    setConfirmSaveOpen(false);
    setFormPondId(log.pondId);
    setRecordedAt(toDatetimeLocalValue(log.recordedAt));
    setTempVal(String(log.tempC));
    setPhVal(String(log.ph));
    setWaterCond(log.waterCondition);
    setWaterCleanliness(log.waterCleanliness);
    setFishActivity(log.fishActivity);
    setFishAppetite(log.fishAppetite);
    setFeedResponse(log.feedResponse);
    setPhysicalCond(log.physicalCondition);
    setSymptoms(log.symptoms);
    setSuspectedIssue(log.suspectedIssue);
    setMortalityCount(String(log.mortalityCount));
    setFeedGivenKg(String(log.feedGivenKg));
    setStatusResult(log.statusResult);
    setInspectNotes(log.notes);
    setMonitoringModalOpen(true);
  };

  const handleValidateBeforeConfirm = (e: React.FormEvent) => {
    e.preventDefault();
    setFormError(null);
    const ph = Number(phVal);
    const tempC = Number(tempVal);
    if (!formPondId) {
      setFormError('Pilihan kolam wajib ditentukan.');
      return;
    }
    const per = getActivePeriod(formPondId);
    if (!editingLog && !per) {
      setFormError(
        'Kolam ini belum memiliki periode budidaya aktif. Ajukan atau mulai periode baru terlebih dahulu.'
      );
      return;
    }
    if (
      !editingLog &&
      per &&
      (per.status === 'Menunggu Penebaran' || per.status === 'Persiapan')
    ) {
      setFormError(
        `Periode ${per.periodNumber} masih berstatus ${per.status}. Konfirmasi penebaran terlebih dahulu.`
      );
      return;
    }
    if (Number.isNaN(ph) || ph < 0 || ph > 14) {
      setFormError('Nilai pH air harus berada pada rentang 0–14.');
      return;
    }
    if (Number.isNaN(tempC) || tempC < 10 || tempC > 45) {
      setFormError('Nilai suhu air harus berada pada rentang 10–45°C.');
      return;
    }
    setConfirmSaveOpen(true);
  };

  const handleConfirmSaveMonitoring = () => {
    const payload = {
      pondId: formPondId,
      recordedAt: recordedAt || new Date().toISOString(),
      ph: Number(phVal),
      tempC: Number(tempVal),
      waterCondition: waterCond,
      waterCleanliness,
      fishActivity,
      fishAppetite,
      feedResponse,
      physicalCondition: physicalCond,
      symptoms,
      suspectedIssue,
      mortalityCount: Math.max(0, Number(mortalityCount) || 0),
      feedGivenKg: Math.max(0, Number(feedGivenKg) || 0),
      statusResult,
      notes: inspectNotes,
    };

    const res = editingLog
      ? updateMonitoringLog(editingLog.id, payload)
      : addMonitoringLog(payload);

    if (!res.success && res.error) {
      setFormError(res.error);
      setConfirmSaveOpen(false);
      return;
    }
    setConfirmSaveOpen(false);
    setMonitoringModalOpen(false);
  };

  function renderModals() {
    const selectedPondForForm = ponds.find((p) => p.id === formPondId);
    const activePeriodForForm = selectedPondForForm
      ? getActivePeriod(selectedPondForForm.id)
      : undefined;

    return (
      <>
        {/* Add / Edit Pond Modal (Admin Only) */}
        <ModalDrawer
          open={pondModalOpen}
          onClose={() => setPondModalOpen(false)}
          title={editingPond ? `Ubah Informasi ${editingPond.name}` : 'Tambah Kolam Permanen Baru'}
          subtitle="Identitas kolam bersifat permanen dan dapat menjalankan banyak periode budidaya"
        >
          <form onSubmit={handleSavePond} className="space-y-4">
            {formError && (
              <div className="p-3 rounded-xl bg-[#FEE2E2] text-xs text-[#991B1B]">
                {formError}
              </div>
            )}

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                  ID / Kode Kolam
                </label>
                <input
                  type="text"
                  required
                  value={pondCode}
                  onChange={(e) => setPondCode(e.target.value)}
                  placeholder="KLM-G"
                  className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
                />
              </div>
              <div>
                <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                  Nama Kolam
                </label>
                <input
                  type="text"
                  required
                  value={pondName}
                  onChange={(e) => setPondName(e.target.value)}
                  placeholder="Kolam G"
                  className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
                />
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
              <div>
                <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                  Tipe Konstruksi
                </label>
                <select
                  value={pondType}
                  onChange={(e) => setPondType(e.target.value as PondType)}
                  className="w-full min-h-[44px] px-3 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
                >
                  <option value="Bioflok">Bioflok</option>
                  <option value="Beton">Beton</option>
                  <option value="Terpal">Terpal</option>
                </select>
              </div>
              <div>
                <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                  Status Kolam
                </label>
                <select
                  value={pondOpStatus}
                  onChange={(e) =>
                    setPondOpStatus(e.target.value as PondOperationalStatus)
                  }
                  className="w-full min-h-[44px] px-3 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
                >
                  <option value="Aktif">Aktif</option>
                  <option value="Persiapan">Persiapan</option>
                  <option value="Pasca Panen">Pasca Panen</option>
                  <option value="Nonaktif">Nonaktif</option>
                </select>
              </div>
              <div>
                <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                  Kategori Fase
                </label>
                <select
                  value={pondStage}
                  onChange={(e) => setPondStage(e.target.value as FishStage)}
                  className="w-full min-h-[44px] px-3 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
                >
                  <option value="Pembesaran">Pembesaran</option>
                  <option value="Siap Panen">Siap Panen</option>
                  <option value="Karantina">Karantina</option>
                </select>
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                  Lokasi Kolam
                </label>
                <input
                  type="text"
                  required
                  value={pondLocation}
                  onChange={(e) => setPondLocation(e.target.value)}
                  placeholder="Sektor Utara"
                  className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
                />
              </div>
              <div>
                <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                  Kapasitas Maks (kg)
                </label>
                <input
                  type="number"
                  min={1}
                  required
                  value={pondCapacityKg}
                  onChange={(e) => setPondCapacityKg(e.target.value)}
                  className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
                />
              </div>
            </div>

            {!editingPond && pondOpStatus === 'Aktif' && (
              <div className="grid grid-cols-2 sm:grid-cols-3 gap-3 pt-1 border-t border-[#E9F2EC]">
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Tanggal Tebar
                  </label>
                  <input
                    type="date"
                    value={pondStockingDate}
                    onChange={(e) => setPondStockingDate(e.target.value)}
                    className="w-full min-h-[44px] px-3 py-2 rounded-xl border border-[#CBE0D3] text-xs font-mono"
                  />
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Bibit Awal (ekor)
                  </label>
                  <input
                    type="number"
                    min={0}
                    value={pondInitialSeed}
                    onChange={(e) => {
                      setPondInitialSeed(e.target.value);
                      setPondPopulation(e.target.value);
                    }}
                    className="w-full min-h-[44px] px-3 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono"
                  />
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Est. Berat (kg)
                  </label>
                  <input
                    type="number"
                    step="0.1"
                    min={0}
                    value={pondWeightKg}
                    onChange={(e) => setPondWeightKg(e.target.value)}
                    className="w-full min-h-[44px] px-3 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono"
                  />
                </div>
              </div>
            )}

            <div className="flex items-center justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setPondModalOpen(false)}
                className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F] cursor-pointer"
              >
                Batal
              </button>
              <button
                type="submit"
                className="min-h-[44px] px-5 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold cursor-pointer"
              >
                {editingPond ? 'Simpan Perubahan' : 'Tambah Kolam'}
              </button>
            </div>
          </form>
        </ModalDrawer>

        {/* Add / Edit Monitoring Modal (NO DO & NO Ammonia) */}
        <ModalDrawer
          open={monitoringModalOpen}
          onClose={() => {
            setConfirmSaveOpen(false);
            setMonitoringModalOpen(false);
          }}
          title={
            editingLog
              ? `Ubah Catatan Monitoring — ${editingLog.pondName}`
              : 'Tambah Catatan Monitoring Kolam'
          }
          subtitle="Terhubung langsung ke periode aktif — input manual kondisi air & kesehatan ikan"
          maxWidthClass="sm:max-w-xl"
        >
          {confirmSaveOpen ? (
            <div className="space-y-4">
              <div className="p-4 rounded-xl bg-[#EDF6F0] border border-[#CBE0D3] space-y-2 text-sm">
                <p className="font-bold text-[#134E35]">
                  Konfirmasi Simpan Hasil Monitoring
                </p>
                <p className="text-[#11241A]">
                  Kolam:{' '}
                  <span className="font-semibold">
                    {selectedPondForForm?.name ?? '-'}{' '}
                    {activePeriodForForm
                      ? `(Periode ${activePeriodForForm.periodNumber})`
                      : ''}
                  </span>
                </p>
                <p className="text-xs text-[#2A4938] font-mono tabular-nums">
                  Suhu {tempVal}°C · pH {phVal} · Air {waterCond} ({waterCleanliness})
                </p>
                <p className="text-xs text-[#2A4938]">
                  Aktivitas: {fishActivity} · Nafsu makan: {fishAppetite} · Fisik:{' '}
                  {physicalCond}
                </p>
                <p className="text-xs text-[#2A4938]">
                  Status pencatatan: <span className="font-bold">{statusResult}</span> ·
                  Kematian (terpisah dari panen): {mortalityCount} ekor
                </p>
              </div>
              <div className="flex items-center justify-end gap-2">
                <button
                  type="button"
                  onClick={() => setConfirmSaveOpen(false)}
                  className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F] cursor-pointer"
                >
                  Periksa Ulang
                </button>
                <button
                  type="button"
                  onClick={handleConfirmSaveMonitoring}
                  className="min-h-[44px] px-5 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold cursor-pointer"
                >
                  Konfirmasi &amp; Simpan
                </button>
              </div>
            </div>
          ) : (
            <form onSubmit={handleValidateBeforeConfirm} className="space-y-4">
              {formError && (
                <div className="p-3 rounded-xl bg-[#FEE2E2] text-xs text-[#991B1B]">
                  {formError}
                </div>
              )}

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Pilihan Kolam &amp; Periode Aktif
                  </label>
                  <select
                    value={formPondId}
                    disabled={Boolean(editingLog)}
                    onChange={(e) => setFormPondId(e.target.value)}
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white disabled:bg-[#F3F7F4]"
                  >
                    {visiblePonds.map((p) => {
                      const per = getActivePeriod(p.id);
                      return (
                        <option key={p.id} value={p.id}>
                          {p.name} —{' '}
                          {per
                            ? `Periode ${per.periodNumber} (${per.status})`
                            : p.operationalStatus}
                        </option>
                      );
                    })}
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Tanggal &amp; Waktu Pemeriksaan
                  </label>
                  <input
                    type="datetime-local"
                    required
                    value={recordedAt}
                    onChange={(e) => setRecordedAt(e.target.value)}
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono"
                  />
                </div>
              </div>

              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Suhu Air (°C)
                  </label>
                  <input
                    type="number"
                    step="0.1"
                    required
                    value={tempVal}
                    onChange={(e) => setTempVal(e.target.value)}
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
                  />
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    pH Air
                  </label>
                  <input
                    type="number"
                    step="0.1"
                    required
                    value={phVal}
                    onChange={(e) => setPhVal(e.target.value)}
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Warna / Kejernihan Air
                  </label>
                  <select
                    value={waterCond}
                    onChange={(e) =>
                      setWaterCond(e.target.value as WaterQuality['clarity'])
                    }
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
                  >
                    <option value="Jernih Hijau">Jernih Hijau</option>
                    <option value="Keruh Ringan">Keruh Ringan</option>
                    <option value="Keruh Pekat">Keruh Pekat</option>
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Kebersihan Air
                  </label>
                  <select
                    value={waterCleanliness}
                    onChange={(e) =>
                      setWaterCleanliness(e.target.value as WaterQuality['cleanliness'])
                    }
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
                  >
                    <option value="Bersih">Bersih</option>
                    <option value="Cukup Bersih">Cukup Bersih</option>
                    <option value="Perlu Pengurasan">Perlu Pengurasan</option>
                  </select>
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Aktivitas Ikan
                  </label>
                  <select
                    value={fishActivity}
                    onChange={(e) =>
                      setFishActivity(e.target.value as FishHealthStatus['activity'])
                    }
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
                  >
                    <option value="Aktif Merata">Aktif Merata</option>
                    <option value="Kurang Aktif">Kurang Aktif</option>
                    <option value="Lemas / Mengambang">Lemas / Mengambang</option>
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Nafsu Makan Ikan
                  </label>
                  <select
                    value={fishAppetite}
                    onChange={(e) =>
                      setFishAppetite(e.target.value as FishHealthStatus['appetite'])
                    }
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
                  >
                    <option value="Sangat Baik">Sangat Baik</option>
                    <option value="Menurun">Menurun</option>
                    <option value="Tidak Mau Makan">Tidak Mau Makan</option>
                  </select>
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Respons Pemberian Pakan
                  </label>
                  <select
                    value={feedResponse}
                    onChange={(e) =>
                      setFeedResponse(e.target.value as FishHealthStatus['feedResponse'])
                    }
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
                  >
                    <option value="Responsif Cepat">Responsif Cepat</option>
                    <option value="Lambat Merespons">Lambat Merespons</option>
                    <option value="Tidak Merespons">Tidak Merespons</option>
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Kondisi Fisik Ikan
                  </label>
                  <select
                    value={physicalCond}
                    onChange={(e) =>
                      setPhysicalCond(
                        e.target.value as FishHealthStatus['physicalCondition']
                      )
                    }
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
                  >
                    <option value="Sehat & Mulus">Sehat &amp; Mulus</option>
                    <option value="Luka Ringan / Sirip Rusak">
                      Luka Ringan / Sirip Rusak
                    </option>
                    <option value="Bercak / Jamur">Bercak / Jamur</option>
                  </select>
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Status Pencatatan
                  </label>
                  <select
                    value={statusResult}
                    onChange={(e) => setStatusResult(e.target.value as PondStatus)}
                    className="w-full min-h-[44px] px-3 py-2 rounded-xl border border-[#CBE0D3] text-sm bg-white"
                  >
                    <option value="Normal">Normal</option>
                    <option value="Perlu Perhatian">Perlu Perhatian</option>
                    <option value="Kritis">Kritis</option>
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Pakan Diberikan (kg)
                  </label>
                  <input
                    type="number"
                    step="0.5"
                    min={0}
                    value={feedGivenKg}
                    onChange={(e) => setFeedGivenKg(e.target.value)}
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
                  />
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Ikan Mati (ekor)
                  </label>
                  <input
                    type="number"
                    min={0}
                    value={mortalityCount}
                    onChange={(e) => setMortalityCount(e.target.value)}
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm font-mono tabular-nums"
                  />
                </div>
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Gejala / Kelainan Terlihat (Opsional)
                  </label>
                  <input
                    type="text"
                    value={symptoms}
                    onChange={(e) => setSymptoms(e.target.value)}
                    placeholder="Contoh: Tidak ada / menggantung"
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
                  />
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                    Dugaan Masalah (Opsional)
                  </label>
                  <input
                    type="text"
                    value={suspectedIssue}
                    onChange={(e) => setSuspectedIssue(e.target.value)}
                    placeholder="Contoh: Sisa pakan atau cuaca"
                    className="w-full min-h-[44px] px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
                  />
                </div>
              </div>

              <div>
                <label className="block text-xs font-medium text-[#1F3A2C] mb-1">
                  Catatan Tambahan Petugas
                </label>
                <textarea
                  rows={2}
                  value={inspectNotes}
                  onChange={(e) => setInspectNotes(e.target.value)}
                  placeholder="Contoh: Penambahan probiotik atau jadwal pergantian air..."
                  className="w-full px-3.5 py-2 rounded-xl border border-[#CBE0D3] text-sm"
                />
              </div>

              <div className="flex items-center justify-end gap-2 pt-2">
                <button
                  type="button"
                  onClick={() => setMonitoringModalOpen(false)}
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

        {/* Cycle Modals */}
        <HarvestModal
          open={Boolean(harvestModalTarget)}
          pond={harvestModalTarget?.pond ?? null}
          period={harvestModalTarget?.period ?? null}
          onClose={() => setHarvestModalTarget(null)}
        />
        <StartPeriodModal
          open={Boolean(startPeriodPond)}
          pond={startPeriodPond}
          nextPeriodNumber={
            startPeriodPond ? getNextPeriodNum(startPeriodPond.id) : 1
          }
          isManager={isAdmin}
          onClose={() => setStartPeriodPond(null)}
        />
        <ReviewRequestModal
          request={reviewingRequest}
          onClose={() => setReviewingRequest(null)}
        />
        <ConfirmStockingModal
          period={confirmStockingPeriod}
          onClose={() => setConfirmStockingPeriod(null)}
        />
        <PeriodDetailModal
          period={detailPeriodObj}
          onClose={() => setDetailPeriodId(null)}
        />

        {/* Confirm Delete Pond */}
        <ModalDrawer
          open={Boolean(confirmDeletePond)}
          onClose={() => setConfirmDeletePond(null)}
          title="Hapus Data Kolam"
          subtitle="Konfirmasi penghapusan kolam permanen"
        >
          <div className="space-y-4">
            <p className="text-sm text-[#11241A]">
              Apakah Anda yakin ingin menghapus{' '}
              <span className="font-semibold">{confirmDeletePond?.name}</span> (
              {confirmDeletePond?.code}) beserta seluruh riwayat periode &amp; monitoring?
            </p>
            <div className="flex items-center justify-end gap-2">
              <button
                type="button"
                onClick={() => setConfirmDeletePond(null)}
                className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F] cursor-pointer"
              >
                Batal
              </button>
              <button
                type="button"
                onClick={() => {
                  if (confirmDeletePond) {
                    deletePond(confirmDeletePond.id);
                    setConfirmDeletePond(null);
                  }
                }}
                className="min-h-[44px] px-5 py-2 rounded-xl bg-[#B91C1C] hover:bg-[#991B1B] text-white text-sm font-semibold cursor-pointer"
              >
                Ya, Hapus Kolam
              </button>
            </div>
          </div>
        </ModalDrawer>

        {/* Confirm Delete Monitoring Log (Admin Only) */}
        <ModalDrawer
          open={Boolean(confirmDeleteLog)}
          onClose={() => setConfirmDeleteLog(null)}
          title="Hapus Catatan Monitoring"
          subtitle="Tindakan khusus Admin / Manager"
        >
          <div className="space-y-4">
            <p className="text-sm text-[#11241A]">
              Hapus catatan monitoring pada{' '}
              <span className="font-semibold">{confirmDeleteLog?.pondName}</span> tanggal{' '}
              {confirmDeleteLog ? formatDateTimeID(confirmDeleteLog.recordedAt) : ''}?
            </p>
            <div className="flex items-center justify-end gap-2">
              <button
                type="button"
                onClick={() => setConfirmDeleteLog(null)}
                className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] text-sm font-medium text-[#546E5F] cursor-pointer"
              >
                Batal
              </button>
              <button
                type="button"
                onClick={() => {
                  if (confirmDeleteLog) {
                    deleteMonitoringLog(confirmDeleteLog.id);
                    setConfirmDeleteLog(null);
                  }
                }}
                className="min-h-[44px] px-5 py-2 rounded-xl bg-[#B91C1C] hover:bg-[#991B1B] text-white text-sm font-semibold cursor-pointer"
              >
                Hapus Catatan
              </button>
            </div>
          </div>
        </ModalDrawer>
      </>
    );
  }

  // Pond Detail View
  if (activePondDetail) {
    const activePeriod = getActivePeriod(activePondDetail.id);
    const pondPeriods = getPondPeriods(activePondDetail.id);
    const pondLogs = monitoringLogs.filter((l) => l.pondId === activePondDetail.id);
    const pondHarvests = harvestRecords.filter(
      (h) => h.pondId === activePondDetail.id
    );
    const pondPendingReq = periodRequests.find(
      (r) => r.pondId === activePondDetail.id && r.status === 'Menunggu Persetujuan'
    );
    const assignedStaff = users.filter(
      (u) => u.role === 'PEGAWAI' && u.assignedPondIds.includes(activePondDetail.id)
    );
    const cultureDays = computeCultureDays(activePeriod?.startDate ?? null);
    const canMonitorNow = Boolean(
      activePeriod &&
        activePeriod.status !== 'Menunggu Penebaran' &&
        activePeriod.status !== 'Persiapan'
    );

    return (
      <div className="space-y-6">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <button
            type="button"
            onClick={() => setSelectedPondId(null)}
            className="min-h-[44px] px-3.5 py-2 rounded-xl border border-[#DCE8E0] bg-white hover:bg-[#EDF6F0] text-sm font-medium text-[#11241A] inline-flex items-center gap-2 cursor-pointer"
          >
            <ArrowLeft className="w-4 h-4" aria-hidden="true" />
            Kembali ke Daftar Kolam
          </button>

          <div className="flex flex-wrap items-center gap-2">
            {isAdmin && (
              <button
                type="button"
                onClick={() => openEditPondModal(activePondDetail)}
                className="min-h-[44px] px-4 py-2 rounded-xl border border-[#DCE8E0] bg-white hover:bg-[#F6FAF7] text-sm font-medium text-[#11241A] inline-flex items-center gap-2 cursor-pointer"
              >
                <Edit3 className="w-4 h-4" aria-hidden="true" />
                Ubah Kolam
              </button>
            )}

            {!activePeriod &&
              activePondDetail.operationalStatus !== 'Nonaktif' &&
              !pondPendingReq && (
                <button
                  type="button"
                  onClick={() => setStartPeriodPond(activePondDetail)}
                  className="min-h-[44px] px-4 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold inline-flex items-center gap-2 cursor-pointer"
                >
                  <Sprout className="w-4 h-4" aria-hidden="true" />
                  {isAdmin ? 'Mulai Periode Baru' : 'Ajukan Periode Baru'}
                </button>
              )}

            {activePeriod &&
              (activePeriod.status === 'Menunggu Penebaran' ||
                activePeriod.status === 'Persiapan') &&
              isAdmin && (
                <button
                  type="button"
                  onClick={() => setConfirmStockingPeriod(activePeriod)}
                  className="min-h-[44px] px-4 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold inline-flex items-center gap-2 cursor-pointer"
                >
                  <Sprout className="w-4 h-4" aria-hidden="true" />
                  Konfirmasi Penebaran
                </button>
              )}

            {canMonitorNow && activePeriod && (
              <>
                <button
                  type="button"
                  onClick={() =>
                    setHarvestModalTarget({
                      pond: activePondDetail,
                      period: activePeriod,
                    })
                  }
                  className="min-h-[44px] px-4 py-2 rounded-xl border border-[#CBE0D3] bg-[#E9F5EE] hover:bg-[#D5ECDF] text-[#134E35] text-sm font-semibold inline-flex items-center gap-2 cursor-pointer"
                >
                  <PackageCheck className="w-4 h-4" aria-hidden="true" />
                  Catat Panen
                </button>
                <button
                  type="button"
                  onClick={() => openAddMonitoringModal(activePondDetail)}
                  className="min-h-[44px] px-4 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold inline-flex items-center gap-2 cursor-pointer"
                >
                  <Plus className="w-4 h-4" aria-hidden="true" />
                  Tambah Monitoring
                </button>
              </>
            )}
          </div>
        </div>

        {/* Pending Approval / Confirmation Alerts inside Detail */}
        {pondPendingReq && (
          <div className="p-4 rounded-2xl bg-[#E0F2FE] border border-[#BAE6FD] flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div className="text-xs space-y-0.5 text-[#075985]">
              <p className="font-bold text-sm">
                Pengajuan Periode {pondPendingReq.proposedPeriodNumber} Menunggu Persetujuan
              </p>
              <p>
                {formatNumber(pondPendingReq.seedCount)} bibit · Rencana tebar{' '}
                {formatDateID(pondPendingReq.plannedStockingDate)} · Oleh{' '}
                {pondPendingReq.requestedBy}
              </p>
            </div>
            {isAdmin && (
              <button
                type="button"
                onClick={() => setReviewingRequest(pondPendingReq)}
                className="min-h-[40px] px-4 py-2 rounded-xl bg-[#0369A1] text-white text-xs font-semibold cursor-pointer shrink-0"
              >
                Tinjau &amp; Putuskan
              </button>
            )}
          </div>
        )}

        {pondHarvests
          .filter((h) => h.confirmationStatus === 'Menunggu Konfirmasi')
          .map((pendingH) => (
            <div
              key={pendingH.id}
              className="p-4 rounded-2xl bg-[#FEF3C7] border border-[#FDE68A] flex flex-col sm:flex-row sm:items-center justify-between gap-3"
            >
              <div className="text-xs space-y-0.5 text-[#92400E]">
                <p className="font-bold text-sm">
                  {pendingH.harvestType} Periode {pendingH.periodNumber} Menunggu Konfirmasi Manager
                </p>
                <p>
                  Berat {pendingH.weightKg} kg
                  {pendingH.fishCount !== null
                    ? ` (${formatNumber(pendingH.fishCount)} ekor)`
                    : ''}{' '}
                  · Dicatat oleh {pendingH.officerName}
                </p>
              </div>
              {isAdmin && (
                <button
                  type="button"
                  onClick={() => confirmHarvestRecord(pendingH.id)}
                  className="min-h-[40px] px-4 py-2 rounded-xl bg-[#134E35] text-white text-xs font-semibold cursor-pointer shrink-0"
                >
                  Konfirmasi &amp; Tutup Periode
                </button>
              )}
            </div>
          ))}

        {/* A. Informasi Umum Kolam & Periode Aktif */}
        <section className="bg-white border border-[#DCE8E0] rounded-2xl p-5 sm:p-6 space-y-4">
          <div className="flex flex-col sm:flex-row sm:items-start justify-between gap-4">
            <div>
              <p className="text-xs font-medium text-[#546E5F]">
                ID {activePondDetail.code} · {activePondDetail.type} ·{' '}
                {activePondDetail.location}
              </p>
              <h2 className="text-xl sm:text-2xl font-bold text-[#11241A] mt-1">
                {activePondDetail.name}
              </h2>
              <p className="text-xs text-[#546E5F] mt-1">
                Penanggung jawab:{' '}
                {assignedStaff.length > 0
                  ? assignedStaff.map((s) => s.name).join(', ')
                  : 'Manager Tambak'}
              </p>
            </div>
            <div className="flex flex-wrap items-center gap-2">
              <PondOperationalStatusLabel
                status={activePondDetail.operationalStatus}
              />
              {activePeriod ? (
                <PeriodStatusLabel status={activePeriod.status} />
              ) : (
                <span className="px-2.5 py-1 rounded-md text-xs font-medium bg-[#F1F5F9] text-[#475569]">
                  Belum Ada Periode Aktif
                </span>
              )}
              <PondStatusLabel status={activePondDetail.status} />
            </div>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 pt-2 border-t border-[#E9F2EC] text-sm">
            <div>
              <p className="text-xs text-[#546E5F]">Periode Berjalan</p>
              <p className="font-semibold text-[#11241A] mt-0.5">
                {activePeriod
                  ? `Periode ${activePeriod.periodNumber} (${activePeriod.status})`
                  : 'Tidak ada (Pasca Panen / Siap)'}
              </p>
            </div>
            <div>
              <p className="text-xs text-[#546E5F]">Tanggal Penebaran</p>
              <p className="font-semibold text-[#11241A] mt-0.5 font-mono tabular-nums">
                {activePeriod?.startDate
                  ? formatDateID(activePeriod.startDate)
                  : activePeriod
                    ? `Rencana ${formatDateID(activePeriod.plannedStockingDate)}`
                    : '-'}
              </p>
            </div>
            <div>
              <p className="text-xs text-[#546E5F]">Lama Masa Budidaya</p>
              <p className="font-semibold text-[#11241A] mt-0.5 font-mono tabular-nums">
                {activePeriod?.startDate ? `${cultureDays} hari` : '-'}
              </p>
            </div>
            <div>
              <p className="text-xs text-[#546E5F]">Kapasitas Maksimal</p>
              <p className="font-semibold text-[#134E35] mt-0.5 font-mono tabular-nums">
                {formatNumber(activePondDetail.capacityKg)} kg
              </p>
            </div>
          </div>

          {isAdmin && (
            <div className="flex flex-wrap items-center gap-2 pt-2 border-t border-[#E9F2EC] text-xs">
              {activePeriod &&
                (activePeriod.status === 'Pembesaran' ||
                  activePeriod.status === 'Siap Panen') && (
                  <>
                    <span className="text-[#546E5F] font-medium">
                      Ubah tahap periode:
                    </span>
                    <button
                      type="button"
                      onClick={() =>
                        updateActivePeriodStatus(
                          activePeriod.id,
                          activePeriod.status === 'Pembesaran'
                            ? 'Siap Panen'
                            : 'Pembesaran'
                        )
                      }
                      className="min-h-[34px] px-3 py-1 rounded-lg border border-[#CBE0D3] bg-[#F6FAF7] hover:bg-[#E9F5EE] font-semibold text-[#134E35] cursor-pointer"
                    >
                      {activePeriod.status === 'Pembesaran'
                        ? 'Tandai Siap Panen'
                        : 'Kembalikan ke Pembesaran'}
                    </button>
                  </>
                )}

              {!activePeriod && (
                <>
                  <span className="text-[#546E5F] font-medium">
                    Status kolam permanen:
                  </span>
                  {(['Pasca Panen', 'Persiapan', 'Nonaktif'] as const).map((st) => (
                    <button
                      key={st}
                      type="button"
                      onClick={() =>
                        updatePondOperationalStatus(activePondDetail.id, st)
                      }
                      className={`min-h-[34px] px-3 py-1 rounded-lg border font-medium cursor-pointer ${
                        activePondDetail.operationalStatus === st
                          ? 'border-[#134E35] bg-[#E9F5EE] text-[#134E35] font-semibold'
                          : 'border-[#DCE8E0] bg-white text-[#546E5F]'
                      }`}
                    >
                      {st}
                    </button>
                  ))}
                </>
              )}
            </div>
          )}
        </section>

        {/* B. Informasi Populasi & Stok Ikan (Periode Aktif, tanpa bar kapasitas) */}
        <section className="bg-white border border-[#DCE8E0] rounded-2xl p-5 sm:p-6 space-y-4">
          <div>
            <h3 className="text-base sm:text-lg font-bold text-[#11241A]">
              Populasi &amp; Berat Ikan{' '}
              {activePeriod ? `(Periode ${activePeriod.periodNumber})` : ''}
            </h3>
            <p className="text-xs text-[#546E5F]">
              Perhitungan populasi (ekor) dan berat (kg) dicatat terpisah; kematian tidak dihitung sebagai panen.
            </p>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
            <div className="p-3.5 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
              <p className="text-xs text-[#546E5F]">Estimasi Populasi</p>
              <p className="text-lg font-bold text-[#11241A] mt-1 font-mono tabular-nums">
                {activePeriod
                  ? `~${formatNumber(activePeriod.estimatedFishCount)} ekor`
                  : '0 ekor'}
              </p>
            </div>
            <div className="p-3.5 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
              <p className="text-xs text-[#546E5F]">Estimasi Berat Total</p>
              <p className="text-lg font-bold text-[#134E35] mt-1 font-mono tabular-nums">
                {activePeriod
                  ? `~${formatNumber(activePeriod.estimatedWeightKg)} kg`
                  : '0 kg'}
              </p>
            </div>
            <div className="p-3.5 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
              <p className="text-xs text-[#546E5F]">Bibit Awal (Aktual)</p>
              <p className="text-lg font-bold text-[#11241A] mt-1 font-mono tabular-nums">
                {activePeriod
                  ? `${formatNumber(activePeriod.initialSeedCount)} ekor`
                  : '-'}
              </p>
            </div>
            <div className="p-3.5 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
              <p className="text-xs text-[#546E5F]">Total Panen Periode</p>
              <p className="text-lg font-bold text-[#134E35] mt-1 font-mono tabular-nums">
                {activePeriod
                  ? `${formatNumber(activePeriod.totalHarvestedWeightKg)} kg`
                  : '0 kg'}
              </p>
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3 pt-2 border-t border-[#E9F2EC] text-xs">
            <div>
              <p className="font-semibold text-[#11241A]">Catatan Penambahan / Bibit</p>
              <p className="text-[#546E5F] mt-0.5">
                {activePeriod?.additionNotes ?? activePondDetail.additionNotes}
              </p>
            </div>
            <div>
              <p className="font-semibold text-[#11241A]">
                Catatan Kematian (Bukan Panen)
              </p>
              <p className="text-[#546E5F] mt-0.5">
                {activePeriod?.mortalityNotes ?? activePondDetail.mortalityNotes}
              </p>
            </div>
            <div>
              <p className="font-semibold text-[#11241A]">Catatan Panen Periode</p>
              <p className="text-[#546E5F] mt-0.5">
                {activePeriod?.harvestNotes ?? activePondDetail.harvestHistoryNote}
              </p>
            </div>
          </div>
        </section>

        {/* C & D. Pemeriksaan Kesehatan Ikan + Kondisi Air Manual */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-5">
          <section className="bg-white border border-[#DCE8E0] rounded-2xl p-5 sm:p-6 space-y-3.5">
            <div className="flex items-center justify-between gap-2">
              <h3 className="text-base font-bold text-[#11241A]">
                Pemeriksaan Kesehatan Ikan
              </h3>
              <PondStatusLabel status={activePondDetail.status} />
            </div>
            <p className="text-xs text-[#546E5F]">
              Indikator pemantauan lapangan petugas (bukan diagnosis penyakit otomatis).
            </p>
            <div className="grid grid-cols-2 gap-3 text-xs pt-1">
              <div>
                <p className="text-[#546E5F]">Aktivitas Ikan</p>
                <p className="font-semibold text-[#11241A] mt-0.5">
                  {activePondDetail.fishHealth.activity}
                </p>
              </div>
              <div>
                <p className="text-[#546E5F]">Nafsu Makan</p>
                <p className="font-semibold text-[#11241A] mt-0.5">
                  {activePondDetail.fishHealth.appetite}
                </p>
              </div>
              <div>
                <p className="text-[#546E5F]">Respons Pakan</p>
                <p className="font-semibold text-[#11241A] mt-0.5">
                  {activePondDetail.fishHealth.feedResponse}
                </p>
              </div>
              <div>
                <p className="text-[#546E5F]">Kondisi Fisik</p>
                <p className="font-semibold text-[#11241A] mt-0.5">
                  {activePondDetail.fishHealth.physicalCondition}
                </p>
              </div>
              <div className="col-span-2">
                <p className="text-[#546E5F]">Gejala / Kelainan Terlihat</p>
                <p className="font-medium text-[#11241A] mt-0.5">
                  {activePondDetail.fishHealth.symptoms}
                </p>
              </div>
              <div className="col-span-2">
                <p className="text-[#546E5F]">Dugaan Masalah &amp; Catatan Petugas</p>
                <p className="font-medium text-[#11241A] mt-0.5">
                  {activePondDetail.fishHealth.suspectedIssue} —{' '}
                  {activePondDetail.fishHealth.officerNote}
                </p>
              </div>
            </div>
          </section>

          <section className="bg-white border border-[#DCE8E0] rounded-2xl p-5 sm:p-6 space-y-3.5">
            <h3 className="text-base font-bold text-[#11241A]">
              Kondisi Air Kolam (Input Manual)
            </h3>
            <p className="text-xs text-[#546E5F]">
              Diperiksa manual pada {formatDateTimeID(activePondDetail.lastCheckedAt)} oleh{' '}
              {activePondDetail.lastCheckedBy}.
            </p>
            <div className="grid grid-cols-2 gap-3 pt-1">
              <div className="p-3.5 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
                <p className="text-xs text-[#546E5F]">Suhu Air</p>
                <p className="text-xl font-bold text-[#11241A] mt-1 font-mono tabular-nums">
                  {activePondDetail.waterQuality.tempC}°C
                </p>
              </div>
              <div className="p-3.5 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
                <p className="text-xs text-[#546E5F]">pH Air</p>
                <p className="text-xl font-bold text-[#11241A] mt-1 font-mono tabular-nums">
                  {activePondDetail.waterQuality.ph.toFixed(1)}
                </p>
              </div>
              <div className="p-3.5 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
                <p className="text-xs text-[#546E5F]">Warna / Kejernihan Air</p>
                <p className="text-sm font-bold text-[#11241A] mt-1">
                  {activePondDetail.waterQuality.clarity}
                </p>
              </div>
              <div className="p-3.5 rounded-xl bg-[#F6FAF7] border border-[#E2EFE7]">
                <p className="text-xs text-[#546E5F]">Kebersihan Air</p>
                <p className="text-sm font-bold text-[#11241A] mt-1">
                  {activePondDetail.waterQuality.cleanliness}
                </p>
              </div>
            </div>
            <p className="text-xs text-[#546E5F] pt-1">
              Catatan air: {activePondDetail.waterQuality.waterNotes}
            </p>
          </section>
        </div>

        {/* E. Riwayat Periode Budidaya */}
        <section className="space-y-3">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div>
              <h3 className="text-base sm:text-lg font-bold text-[#11241A]">
                Riwayat Periode Budidaya ({pondPeriods.length})
              </h3>
              <p className="text-xs text-[#546E5F]">
                Pilih periode untuk melihat catatan monitoring, panen, dan aktivitas terkait.
              </p>
            </div>
            {!activePeriod &&
              activePondDetail.operationalStatus !== 'Nonaktif' &&
              !pondPendingReq && (
                <button
                  type="button"
                  onClick={() => setStartPeriodPond(activePondDetail)}
                  className="min-h-[40px] px-3.5 py-1.5 rounded-xl bg-[#134E35] text-white text-xs font-semibold cursor-pointer"
                >
                  {isAdmin ? '+ Mulai Periode Baru' : '+ Ajukan Periode Baru'}
                </button>
              )}
          </div>

          {pondPeriods.length === 0 ? (
            <EmptyState
              title="Belum Ada Riwayat Periode"
              description="Kolam permanen ini belum memiliki siklus budidaya tercatat."
              actionLabel={isAdmin ? 'Mulai Periode 1' : 'Ajukan Periode 1'}
              onAction={() => setStartPeriodPond(activePondDetail)}
            />
          ) : (
            <div className="bg-white border border-[#DCE8E0] rounded-2xl divide-y divide-[#E9F2EC]">
              {pondPeriods.map((per) => (
                <div
                  key={per.id}
                  className="p-4 sm:p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-3"
                >
                  <div className="space-y-1">
                    <div className="flex flex-wrap items-center gap-2.5">
                      <span className="text-sm font-bold text-[#11241A]">
                        Periode {per.periodNumber}
                      </span>
                      <PeriodStatusLabel status={per.status} />
                    </div>
                    <p className="text-xs text-[#546E5F] font-mono tabular-nums">
                      Mulai:{' '}
                      {per.startDate
                        ? formatDateID(per.startDate)
                        : `Rencana ${formatDateID(per.plannedStockingDate)}`}{' '}
                      · Selesai: {per.endDate ? formatDateID(per.endDate) : 'Berjalan'}
                    </p>
                    <p className="text-xs text-[#2A4938] font-mono tabular-nums">
                      Bibit awal: {formatNumber(per.initialSeedCount)} ekor · Total panen:{' '}
                      {formatNumber(per.totalHarvestedWeightKg)} kg
                      {per.totalHarvestedFishCount > 0
                        ? ` (${formatNumber(per.totalHarvestedFishCount)} ekor)`
                        : ''}{' '}
                      · Mortalitas: {formatNumber(per.totalMortalityCount)} ekor
                    </p>
                  </div>

                  <div className="flex items-center gap-2 shrink-0">
                    {isAdmin &&
                      (per.status === 'Menunggu Penebaran' ||
                        per.status === 'Persiapan') && (
                        <button
                          type="button"
                          onClick={() => setConfirmStockingPeriod(per)}
                          className="min-h-[38px] px-3 py-1.5 rounded-xl bg-[#134E35] text-white text-xs font-semibold cursor-pointer"
                        >
                          Konfirmasi Penebaran
                        </button>
                      )}
                    <button
                      type="button"
                      onClick={() => setDetailPeriodId(per.id)}
                      className="min-h-[38px] px-3.5 py-1.5 rounded-xl border border-[#DCE8E0] hover:bg-[#EDF6F0] text-xs font-semibold text-[#134E35] cursor-pointer"
                    >
                      Lihat Detail Periode
                    </button>
                  </div>
                </div>
              ))}
            </div>
          )}
        </section>

        {/* F. Riwayat Monitoring Kolam */}
        <section className="space-y-3">
          <div className="flex items-center justify-between gap-2">
            <h3 className="text-base sm:text-lg font-bold text-[#11241A]">
              Riwayat Monitoring ({pondLogs.length})
            </h3>
            {canMonitorNow && (
              <button
                type="button"
                onClick={() => openAddMonitoringModal(activePondDetail)}
                className="min-h-[40px] px-3.5 py-1.5 rounded-xl bg-[#E9F5EE] text-xs font-semibold text-[#134E35] hover:bg-[#D5ECDF] cursor-pointer"
              >
                + Tambah Catatan
              </button>
            )}
          </div>

          {pondLogs.length === 0 ? (
            <EmptyState
              title="Belum Ada Catatan Monitoring"
              description="Catat pemeriksaan suhu air, pH air, dan kesehatan ikan untuk periode aktif kolam ini."
            />
          ) : (
            <div className="bg-white border border-[#DCE8E0] rounded-2xl divide-y divide-[#E9F2EC]">
              {pondLogs.map((log) => {
                const parentPer = periods.find((p) => p.id === log.periodId);
                const isReadOnlyPeriod = parentPer?.status === 'Selesai';
                return (
                  <div key={log.id} className="p-4 sm:p-5 space-y-2">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <div className="flex flex-wrap items-center gap-2.5">
                        <PondStatusLabel status={log.statusResult} />
                        <span className="text-xs font-semibold text-[#134E35]">
                          Periode {log.periodNumber}
                        </span>
                        <span className="text-xs font-semibold text-[#11241A]">
                          {log.fishActivity} · Nafsu makan{' '}
                          {log.fishAppetite.toLowerCase()}
                        </span>
                      </div>

                      <div className="flex items-center gap-2">
                        <span className="text-xs text-[#546E5F] font-mono tabular-nums">
                          {formatDateTimeID(log.recordedAt)} · {log.recordedBy}
                        </span>
                        {isAdmin && !isReadOnlyPeriod && (
                          <div className="flex items-center gap-1">
                            <button
                              type="button"
                              onClick={() => openEditMonitoringModal(log)}
                              aria-label="Ubah catatan monitoring"
                              className="min-h-[36px] min-w-[36px] flex items-center justify-center rounded-lg text-[#546E5F] hover:bg-[#EDF6F0] hover:text-[#134E35] cursor-pointer"
                            >
                              <Edit3 className="w-4 h-4" />
                            </button>
                            <button
                              type="button"
                              onClick={() => setConfirmDeleteLog(log)}
                              aria-label="Hapus catatan monitoring"
                              className="min-h-[36px] min-w-[36px] flex items-center justify-center rounded-lg text-[#546E5F] hover:bg-[#FEE2E2] hover:text-[#B91C1C] cursor-pointer"
                            >
                              <Trash2 className="w-4 h-4" />
                            </button>
                          </div>
                        )}
                      </div>
                    </div>
                    <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-xs font-mono tabular-nums text-[#2A4938]">
                      <span>Suhu {log.tempC}°C</span>
                      <span>pH {log.ph.toFixed(1)}</span>
                      <span>
                        Air: {log.waterCondition} ({log.waterCleanliness})
                      </span>
                      <span>Pakan {log.feedGivenKg} kg</span>
                      <span>Mati {log.mortalityCount} ekor</span>
                    </div>
                    <p className="text-xs text-[#546E5F]">
                      Fisik: {log.physicalCondition} · Catatan: {log.notes}
                    </p>
                  </div>
                );
              })}
            </div>
          )}
        </section>

        {renderModals()}
      </div>
    );
  }

  // Pond List View
  return (
    <div className="space-y-5">
      {/* Top 5-metric Summary Strip */}
      <section className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-3">
        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4">
          <p className="text-xs text-[#546E5F]">Kolam Aktif / Total</p>
          <p className="text-xl font-bold text-[#11241A] mt-1 font-mono tabular-nums">
            {activeOperationalPonds} / {visiblePonds.length}
          </p>
        </div>
        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4">
          <p className="text-xs text-[#546E5F]">Kondisi Normal</p>
          <p className="text-xl font-bold text-[#15803D] mt-1 font-mono tabular-nums">
            {normalPondsCount}
          </p>
        </div>
        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4">
          <p className="text-xs text-[#546E5F]">Perlu Perhatian</p>
          <p className="text-xl font-bold text-[#B45309] mt-1 font-mono tabular-nums">
            {attentionPondsCount}
          </p>
        </div>
        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4">
          <p className="text-xs text-[#546E5F]">Est. Populasi Ikan</p>
          <p className="text-xl font-bold text-[#11241A] mt-1 font-mono tabular-nums">
            {formatNumber(totalEstPopulation)}
          </p>
        </div>
        <div className="bg-white border border-[#DCE8E0] rounded-2xl p-4 col-span-2 sm:col-span-1">
          <p className="text-xs text-[#546E5F]">Est. Berat Ikan</p>
          <p className="text-xl font-bold text-[#134E35] mt-1 font-mono tabular-nums">
            {formatNumber(Math.round(totalEstWeightKg))} kg
          </p>
        </div>
      </section>

      {/* Pending Period Requests & Harvest Confirmations Banner */}
      {(pendingRequests.length > 0 || pendingHarvests.length > 0) && (
        <section className="space-y-2.5">
          {pendingRequests.map((req) => (
            <div
              key={req.id}
              className="p-4 rounded-2xl bg-[#F0F9FF] border border-[#BAE6FD] flex flex-col sm:flex-row sm:items-center justify-between gap-3"
            >
              <div className="space-y-0.5 text-xs">
                <p className="text-sm font-bold text-[#075985] flex items-center gap-1.5">
                  <ClipboardList className="w-4 h-4" />
                  Pengajuan Periode {req.proposedPeriodNumber} — {req.pondName}
                </p>
                <p className="text-[#0C4A6E]">
                  {formatNumber(req.seedCount)} bibit ({req.seedSource}) · Rencana tebar{' '}
                  {formatDateID(req.plannedStockingDate)} · Diajukan oleh {req.requestedBy}
                </p>
              </div>
              {isAdmin ? (
                <button
                  type="button"
                  onClick={() => setReviewingRequest(req)}
                  className="min-h-[40px] px-4 py-2 rounded-xl bg-[#0369A1] hover:bg-[#075985] text-white text-xs font-semibold cursor-pointer shrink-0"
                >
                  Setujui / Tolak
                </button>
              ) : (
                <span className="text-xs font-semibold text-[#0369A1] shrink-0">
                  Menunggu Persetujuan Manager
                </span>
              )}
            </div>
          ))}

          {pendingHarvests.map((h) => (
            <div
              key={h.id}
              className="p-4 rounded-2xl bg-[#FEF3C7] border border-[#FDE68A] flex flex-col sm:flex-row sm:items-center justify-between gap-3"
            >
              <div className="space-y-0.5 text-xs">
                <p className="text-sm font-bold text-[#92400E] flex items-center gap-1.5">
                  <PackageCheck className="w-4 h-4" />
                  Konfirmasi {h.harvestType} — {h.pondName} (Periode {h.periodNumber})
                </p>
                <p className="text-[#78350F]">
                  Berat {h.weightKg} kg
                  {h.fishCount !== null ? ` (${formatNumber(h.fishCount)} ekor)` : ''} ·
                  Dicatat oleh {h.officerName}
                </p>
              </div>
              {isAdmin ? (
                <button
                  type="button"
                  onClick={() => confirmHarvestRecord(h.id)}
                  className="min-h-[40px] px-4 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-xs font-semibold inline-flex items-center gap-1.5 cursor-pointer shrink-0"
                >
                  <CheckCircle2 className="w-4 h-4" />
                  Konfirmasi &amp; Tutup Periode
                </button>
              ) : (
                <span className="text-xs font-semibold text-[#92400E] shrink-0">
                  Menunggu Konfirmasi Manager
                </span>
              )}
            </div>
          ))}
        </section>
      )}

      {/* Search, Filter Status & Operational Status, Actions */}
      <div className="flex flex-col gap-3">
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
              placeholder="Cari nama kolam, kode, lokasi, atau status..."
              className="w-full min-h-[44px] pl-10 pr-4 py-2 rounded-xl border border-[#DCE8E0] bg-white text-sm text-[#11241A] placeholder:text-[#7E9A8A] focus:border-[#1B7A50] focus:outline-none"
            />
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <button
              type="button"
              onClick={() => openAddMonitoringModal()}
              className="min-h-[44px] px-4 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-sm font-semibold inline-flex items-center gap-2 cursor-pointer whitespace-nowrap"
            >
              <Droplets className="w-4 h-4" aria-hidden="true" />
              Tambah Monitoring
            </button>

            {isAdmin && (
              <button
                type="button"
                onClick={openAddPondModal}
                className="min-h-[44px] px-4 py-2 rounded-xl border border-[#CBE0D3] bg-white hover:bg-[#EDF6F0] text-[#134E35] text-sm font-semibold inline-flex items-center gap-2 cursor-pointer whitespace-nowrap"
              >
                <Plus className="w-4 h-4" aria-hidden="true" />
                Tambah Kolam
              </button>
            )}
          </div>
        </div>

        {/* Filters */}
        <div className="flex flex-wrap items-center gap-2.5">
          <div className="flex items-center gap-1 p-1 rounded-xl bg-[#E7F2EB] overflow-x-auto">
            {(['Semua', 'Normal', 'Perlu Perhatian', 'Kritis'] as const).map((status) => (
              <button
                key={status}
                type="button"
                onClick={() => setStatusFilter(status)}
                className={`min-h-[34px] px-3 py-1 rounded-lg text-xs font-medium whitespace-nowrap cursor-pointer ${
                  statusFilter === status
                    ? 'bg-white text-[#134E35] shadow-xs font-semibold'
                    : 'text-[#4D6959]'
                }`}
              >
                {status}
              </button>
            ))}
          </div>

          <div className="flex items-center gap-1 p-1 rounded-xl bg-[#E7F2EB] overflow-x-auto">
            {(
              ['Semua', 'Aktif', 'Pasca Panen', 'Persiapan', 'Nonaktif'] as const
            ).map((st) => (
              <button
                key={st}
                type="button"
                onClick={() => setOpFilter(st)}
                className={`min-h-[34px] px-3 py-1 rounded-lg text-xs font-medium whitespace-nowrap cursor-pointer ${
                  opFilter === st
                    ? 'bg-white text-[#134E35] shadow-xs font-semibold'
                    : 'text-[#4D6959]'
                }`}
              >
                {st}
              </button>
            ))}
          </div>
        </div>
      </div>

      {/* Pond Cards Grid — Two Stacked Bars (Bagian Populasi + Air), NO Capacity Bar */}
      {filteredPonds.length === 0 ? (
        <EmptyState
          title="Tidak Ada Kolam yang Cocok"
          description="Coba ubah filter status, status kolam, atau kata kunci pencarian Anda."
          actionLabel="Tampilkan Semua"
          onAction={() => {
            setStatusFilter('Semua');
            setOpFilter('Semua');
            setSearchQuery('');
          }}
        />
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
          {filteredPonds.map((pond) => {
            const activePeriod = getActivePeriod(pond.id);
            const pendingReq = periodRequests.find(
              (r) => r.pondId === pond.id && r.status === 'Menunggu Persetujuan'
            );
            const hasStockedFish = Boolean(
              activePeriod &&
                activePeriod.status !== 'Menunggu Penebaran' &&
                activePeriod.status !== 'Persiapan'
            );

            return (
              <article
                key={pond.id}
                className="bg-white border border-[#DCE8E0] rounded-2xl p-5 flex flex-col justify-between gap-4 hover:border-[#B6D5C3] transition-colors"
              >
                <div className="space-y-3.5">
                  {/* Card Header: Identity & Status */}
                  <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0">
                      <p className="text-xs text-[#546E5F]">
                        {pond.code} · {pond.type} · {pond.location}
                      </p>
                      <button
                        type="button"
                        onClick={() => setSelectedPondId(pond.id)}
                        className="text-left text-base sm:text-lg font-bold text-[#11241A] hover:text-[#134E35] mt-0.5 cursor-pointer"
                      >
                        {pond.name}
                      </button>
                    </div>
                    <PondStatusLabel status={pond.status} />
                  </div>

                  {/* Separated Pond Status vs Period Status */}
                  <div className="flex flex-wrap items-center gap-2">
                    <PondOperationalStatusLabel status={pond.operationalStatus} />
                    {activePeriod ? (
                      <span className="inline-flex items-center gap-1.5 text-xs font-medium text-[#134E35]">
                        <span>Periode {activePeriod.periodNumber}:</span>
                        <PeriodStatusLabel status={activePeriod.status} />
                      </span>
                    ) : (
                      <span className="text-xs text-[#546E5F]">
                        {pendingReq
                          ? `Pengajuan Periode ${pendingReq.proposedPeriodNumber} menunggu`
                          : 'Belum ada periode aktif'}
                      </span>
                    )}
                  </div>

                  {/* BAR 1: Bagian Populasi (Stacked Full Width) */}
                  <div className="rounded-xl bg-[#F6FAF7] border border-[#E2EFE7] px-4 py-3 space-y-1">
                    <p className="text-[11px] font-semibold text-[#546E5F]">
                      Bagian Populasi
                    </p>
                    {hasStockedFish && activePeriod ? (
                      <div className="flex items-baseline justify-between gap-3">
                        <p className="text-sm sm:text-base font-bold text-[#11241A] font-mono tabular-nums">
                          {formatNumber(activePeriod.estimatedFishCount)} ekor
                        </p>
                        <p className="text-sm sm:text-base font-bold text-[#134E35] font-mono tabular-nums">
                          {formatNumber(activePeriod.estimatedWeightKg)} kg
                        </p>
                      </div>
                    ) : activePeriod ? (
                      <p className="text-xs font-medium text-[#075985]">
                        Periode {activePeriod.periodNumber} ({activePeriod.status}) — rencana{' '}
                        {formatNumber(activePeriod.initialSeedCount)} ekor
                      </p>
                    ) : (
                      <p className="text-xs font-medium text-[#546E5F]">
                        Belum ada populasi aktif ({pond.operationalStatus})
                      </p>
                    )}
                  </div>

                  {/* BAR 2: Kondisi Air Manual (Stacked Full Width below Populasi) */}
                  <div className="rounded-xl bg-[#F6FAF7] border border-[#E2EFE7] px-4 py-3 space-y-1">
                    <p className="text-[11px] font-semibold text-[#546E5F]">
                      Air (Manual)
                    </p>
                    <div className="flex flex-wrap items-center justify-between gap-2 text-sm font-bold text-[#11241A]">
                      <span className="font-mono tabular-nums">
                        pH {pond.waterQuality.ph.toFixed(1)}
                      </span>
                      <span className="text-xs sm:text-sm font-semibold text-[#134E35]">
                        {pond.waterQuality.clarity}
                      </span>
                    </div>
                  </div>

                  {/* Catatan & Monitoring Terakhir with generous breathing room */}
                  <div className="space-y-1.5 pt-0.5">
                    <p className="text-xs font-semibold text-[#11241A]">Catatan</p>
                    <p className="text-xs text-[#546E5F] leading-relaxed">
                      {pond.fishHealthNote}
                    </p>
                    <p className="text-[11px] text-[#6B8576] inline-flex items-center gap-1 font-mono tabular-nums pt-0.5">
                      <Calendar className="w-3 h-3" aria-hidden="true" />
                      Monitoring terakhir: {formatDateTimeID(pond.lastCheckedAt)}
                    </p>
                  </div>
                </div>

                {/* Card Actions */}
                <div className="pt-3 border-t border-[#E9F2EC] flex flex-wrap items-center justify-between gap-2">
                  {hasStockedFish && activePeriod ? (
                    <div className="flex items-center gap-1.5">
                      <button
                        type="button"
                        onClick={() => openAddMonitoringModal(pond)}
                        className="min-h-[40px] px-3 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-xs font-semibold inline-flex items-center gap-1.5 cursor-pointer whitespace-nowrap"
                      >
                        <Droplets className="w-3.5 h-3.5" aria-hidden="true" />
                        Monitoring
                      </button>
                      <button
                        type="button"
                        onClick={() =>
                          setHarvestModalTarget({ pond, period: activePeriod })
                        }
                        className="min-h-[40px] px-3 py-2 rounded-xl bg-[#E9F5EE] hover:bg-[#D5ECDF] text-[#134E35] text-xs font-semibold inline-flex items-center gap-1 cursor-pointer whitespace-nowrap"
                      >
                        <PackageCheck className="w-3.5 h-3.5" aria-hidden="true" />
                        Panen
                      </button>
                    </div>
                  ) : activePeriod && isAdmin ? (
                    <button
                      type="button"
                      onClick={() => setConfirmStockingPeriod(activePeriod)}
                      className="min-h-[40px] px-3 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-xs font-semibold inline-flex items-center gap-1.5 cursor-pointer whitespace-nowrap"
                    >
                      <Sprout className="w-3.5 h-3.5" aria-hidden="true" />
                      Konfirmasi Tebar
                    </button>
                  ) : !activePeriod &&
                    pond.operationalStatus !== 'Nonaktif' &&
                    !pendingReq ? (
                    <button
                      type="button"
                      onClick={() => setStartPeriodPond(pond)}
                      className="min-h-[40px] px-3 py-2 rounded-xl bg-[#134E35] hover:bg-[#1B6847] text-white text-xs font-semibold inline-flex items-center gap-1.5 cursor-pointer whitespace-nowrap"
                    >
                      <Sprout className="w-3.5 h-3.5" aria-hidden="true" />
                      {isAdmin ? 'Mulai Periode' : 'Ajukan Periode'}
                    </button>
                  ) : pendingReq && isAdmin ? (
                    <button
                      type="button"
                      onClick={() => setReviewingRequest(pendingReq)}
                      className="min-h-[40px] px-3 py-2 rounded-xl bg-[#0369A1] text-white text-xs font-semibold cursor-pointer whitespace-nowrap"
                    >
                      Tinjau Pengajuan
                    </button>
                  ) : (
                    <span className="text-xs text-[#546E5F]">
                      {activePeriod ? activePeriod.status : 'Menunggu'}
                    </span>
                  )}

                  <div className="flex items-center gap-1">
                    <button
                      type="button"
                      onClick={() => setSelectedPondId(pond.id)}
                      className="min-h-[40px] px-3 py-2 rounded-xl border border-[#DCE8E0] hover:bg-[#EDF6F0] text-xs font-medium text-[#134E35] inline-flex items-center gap-1 cursor-pointer whitespace-nowrap"
                    >
                      <Waves className="w-3.5 h-3.5" aria-hidden="true" />
                      Detail
                    </button>

                    {isAdmin && (
                      <>
                        <button
                          type="button"
                          onClick={() => openEditPondModal(pond)}
                          aria-label={`Ubah ${pond.name}`}
                          className="min-h-[40px] min-w-[40px] flex items-center justify-center rounded-xl text-[#546E5F] hover:bg-[#EDF6F0] hover:text-[#134E35] cursor-pointer"
                        >
                          <Edit3 className="w-4 h-4" />
                        </button>
                        <button
                          type="button"
                          onClick={() => setConfirmDeletePond(pond)}
                          aria-label={`Hapus ${pond.name}`}
                          className="min-h-[40px] min-w-[40px] flex items-center justify-center rounded-xl text-[#546E5F] hover:bg-[#FEE2E2] hover:text-[#B91C1C] cursor-pointer"
                        >
                          <Trash2 className="w-4 h-4" />
                        </button>
                      </>
                    )}
                  </div>
                </div>
              </article>
            );
          })}
        </div>
      )}

      {renderModals()}
    </div>
  );
}
