import React, { createContext, useContext, useEffect, useState } from 'react';
import {
  INITIAL_ACTIVITY_LOGS,
  INITIAL_HARVEST_RECORDS,
  INITIAL_MONITORING_LOGS,
  INITIAL_ORDERS,
  INITIAL_PERIODS,
  INITIAL_PERIOD_REQUESTS,
  INITIAL_PONDS,
  INITIAL_REVENUE_ENTRIES,
  INITIAL_STOCK_BATCHES,
  INITIAL_STOCK_MOVEMENTS,
  INITIAL_USERS,
} from '../data/mockData';
import {
  ActivityCategory,
  ActivityLog,
  CultivationPeriod,
  CustomerOrder,
  FishHealthStatus,
  HarvestRecord,
  HarvestType,
  HistoricalCorrection,
  ModuleId,
  MonitoringLog,
  OrderStatus,
  PeriodStartRequest,
  PeriodStatus,
  Pond,
  PondOperationalStatus,
  PondStatus,
  RevenueEntry,
  StockBatch,
  StockCategory,
  StockMovement,
  StockReason,
  UserAccount,
  WaterQuality,
} from '../types/lelequ';
import {
  canAccessModule,
  canAccessPond,
  canManageOrders,
  canManagePonds,
  canManageUsers,
} from '../utils/rbac';

interface PersistedState {
  users: UserAccount[];
  ponds: Pond[];
  periods: CultivationPeriod[];
  harvestRecords: HarvestRecord[];
  periodRequests: PeriodStartRequest[];
  monitoringLogs: MonitoringLog[];
  stockBatches: StockBatch[];
  stockMovements: StockMovement[];
  orders: CustomerOrder[];
  revenueEntries: RevenueEntry[];
  activityLogs: ActivityLog[];
  currentUserId: string | null;
}

const STORAGE_KEY = 'lelequ_app_state_v4';

function loadInitialState(): PersistedState {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw) as PersistedState;
      if (
        parsed &&
        Array.isArray(parsed.users) &&
        Array.isArray(parsed.ponds) &&
        Array.isArray(parsed.periods) &&
        Array.isArray(parsed.harvestRecords) &&
        Array.isArray(parsed.periodRequests)
      ) {
        return parsed;
      }
    }
  } catch {
    // Fallback to initial seed data
  }
  return {
    users: INITIAL_USERS,
    ponds: INITIAL_PONDS,
    periods: INITIAL_PERIODS,
    harvestRecords: INITIAL_HARVEST_RECORDS,
    periodRequests: INITIAL_PERIOD_REQUESTS,
    monitoringLogs: INITIAL_MONITORING_LOGS,
    stockBatches: INITIAL_STOCK_BATCHES,
    stockMovements: INITIAL_STOCK_MOVEMENTS,
    orders: INITIAL_ORDERS,
    revenueEntries: INITIAL_REVENUE_ENTRIES,
    activityLogs: INITIAL_ACTIVITY_LOGS,
    currentUserId: null,
  };
}

export interface AddPondInput {
  code: string;
  name: string;
  type: Pond['type'];
  location: string;
  stockingDate: string;
  capacityKg: number;
  capacity: number;
  initialSeedCount: number;
  population: number;
  estimatedWeightKg: number;
  avgWeightGrams: number;
  fishStage: Pond['fishStage'];
  operationalStatus: PondOperationalStatus;
}

export interface AddMonitoringInput {
  pondId: string;
  recordedAt: string;
  ph: number;
  tempC: number;
  waterCondition: WaterQuality['clarity'];
  waterCleanliness: WaterQuality['cleanliness'];
  fishActivity: FishHealthStatus['activity'];
  fishAppetite: FishHealthStatus['appetite'];
  feedResponse: FishHealthStatus['feedResponse'];
  physicalCondition: FishHealthStatus['physicalCondition'];
  symptoms: string;
  suspectedIssue: string;
  mortalityCount: number;
  feedGivenKg: number;
  statusResult: PondStatus;
  notes: string;
}

export interface RecordHarvestInput {
  pondId: string;
  periodId: string;
  harvestType: HarvestType;
  harvestDate: string;
  fishCount: number | null;
  weightKg: number;
  notes: string;
}

export interface SubmitPeriodRequestInput {
  pondId: string;
  seedCount: number;
  initialWeightKg: number;
  plannedStockingDate: string;
  seedSource: string;
  notes: string;
}

export interface CreateDirectPeriodInput {
  pondId: string;
  seedCount: number;
  initialWeightKg: number;
  plannedStockingDate: string;
  seedSource: string;
  confirmImmediately: boolean;
  notes: string;
}

export interface ConfirmStockingInput {
  periodId: string;
  actualStockingDate: string;
  actualSeedCount: number;
  actualInitialWeightKg: number;
  seedSource: string;
  notes: string;
}

export interface CorrectHistoricalPeriodInput {
  periodId: string;
  reason: string;
  totalHarvestedWeightKg: number;
  totalHarvestedFishCount: number;
  totalMortalityCount: number;
  harvestNotes: string;
}

export interface RecordStockInput {
  pondId: string;
  category: StockCategory;
  sizeGrade: string;
  reason: StockReason;
  quantityEkor: number;
  weightKg: number;
  note: string;
}

export interface CreateOrderInput {
  customerName: string;
  customerPhone: string;
  customerAddress: string;
  pondId: string;
  sizeGrade: string;
  weightKg: number;
  pricePerKg: number;
  deliveryDate: string;
  paymentMethod: CustomerOrder['paymentMethod'];
  notes: string;
}

export interface AddUserInput {
  name: string;
  email: string;
  password: string;
  jobTitle: string;
  phone: string;
  assignedPondIds: string[];
}

interface LeleQuContextValue {
  currentUser: UserAccount | null;
  activeModule: ModuleId;
  selectedPondId: string | null;
  accessAlert: string | null;
  toastMessage: string | null;
  users: UserAccount[];
  ponds: Pond[];
  periods: CultivationPeriod[];
  harvestRecords: HarvestRecord[];
  periodRequests: PeriodStartRequest[];
  monitoringLogs: MonitoringLog[];
  stockBatches: StockBatch[];
  stockMovements: StockMovement[];
  orders: CustomerOrder[];
  revenueEntries: RevenueEntry[];
  activityLogs: ActivityLog[];
  login: (identifier: string, password: string) => { success: boolean; error?: string };
  logout: () => void;
  navigate: (moduleId: ModuleId, options?: { pondId?: string | null }) => void;
  setSelectedPondId: (pondId: string | null) => void;
  dismissAccessAlert: () => void;
  dismissToast: () => void;
  addPond: (input: AddPondInput) => { success: boolean; error?: string };
  updatePond: (pondId: string, patch: Partial<AddPondInput>) => { success: boolean; error?: string };
  deletePond: (pondId: string) => { success: boolean; error?: string };
  updatePondOperationalStatus: (
    pondId: string,
    status: PondOperationalStatus
  ) => { success: boolean; error?: string };
  addMonitoringLog: (input: AddMonitoringInput) => { success: boolean; error?: string };
  updateMonitoringLog: (logId: string, input: AddMonitoringInput) => { success: boolean; error?: string };
  deleteMonitoringLog: (logId: string) => { success: boolean; error?: string };
  recordHarvest: (input: RecordHarvestInput) => { success: boolean; error?: string };
  confirmHarvestRecord: (harvestId: string) => { success: boolean; error?: string };
  submitPeriodRequest: (input: SubmitPeriodRequestInput) => { success: boolean; error?: string };
  reviewPeriodRequest: (
    requestId: string,
    approve: boolean,
    reviewNote: string
  ) => { success: boolean; error?: string };
  createDirectPeriod: (input: CreateDirectPeriodInput) => { success: boolean; error?: string };
  confirmPeriodStocking: (input: ConfirmStockingInput) => { success: boolean; error?: string };
  updateActivePeriodStatus: (
    periodId: string,
    status: Extract<PeriodStatus, 'Pembesaran' | 'Siap Panen' | 'Panen'>
  ) => { success: boolean; error?: string };
  correctCompletedPeriod: (
    input: CorrectHistoricalPeriodInput
  ) => { success: boolean; error?: string };
  recordStockIn: (input: RecordStockInput) => { success: boolean; error?: string };
  recordStockOut: (input: RecordStockInput) => { success: boolean; error?: string };
  createOrder: (input: CreateOrderInput) => { success: boolean; error?: string };
  updateOrderStatus: (orderId: string, nextStatus: OrderStatus) => { success: boolean; error?: string };
  addUserAccount: (input: AddUserInput) => { success: boolean; error?: string };
  toggleUserActive: (userId: string) => { success: boolean; error?: string };
  updateUserAssignedPonds: (userId: string, pondIds: string[]) => { success: boolean; error?: string };
  resetDemoData: () => void;
}

const LeleQuContext = createContext<LeleQuContextValue | undefined>(undefined);

export function LeleQuProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<PersistedState>(loadInitialState);
  const [activeModule, setActiveModule] = useState<ModuleId>('dashboard');
  const [selectedPondId, setSelectedPondId] = useState<string | null>(null);
  const [accessAlert, setAccessAlert] = useState<string | null>(null);
  const [toastMessage, setToastMessage] = useState<string | null>(null);

  useEffect(() => {
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch {
      // Ignore storage quota errors
    }
  }, [state]);

  useEffect(() => {
    if (!toastMessage) return;
    const timer = setTimeout(() => setToastMessage(null), 3600);
    return () => clearTimeout(timer);
  }, [toastMessage]);

  const currentUser =
    state.currentUserId !== null
      ? state.users.find((u) => u.id === state.currentUserId && u.active) ?? null
      : null;

  const appendActivity = (
    prev: PersistedState,
    actor: UserAccount,
    category: ActivityCategory,
    action: string,
    detail: string,
    pondId?: string,
    periodId?: string
  ): ActivityLog[] => {
    const newEntry: ActivityLog = {
      id: `act-${Date.now()}-${Math.random().toString(36).slice(2, 6)}`,
      timestamp: new Date().toISOString(),
      actorName: actor.name,
      actorRole: actor.role,
      category,
      action,
      detail,
      pondId,
      periodId,
    };
    return [newEntry, ...prev.activityLogs];
  };

  const getActivePeriodForPond = (
    periods: CultivationPeriod[],
    pondId: string
  ): CultivationPeriod | undefined => {
    return periods.find((p) => p.pondId === pondId && p.status !== 'Selesai');
  };

  const getNextPeriodNumber = (
    periods: CultivationPeriod[],
    pondId: string
  ): number => {
    const pondPeriods = periods.filter((p) => p.pondId === pondId);
    if (pondPeriods.length === 0) return 1;
    return Math.max(...pondPeriods.map((p) => p.periodNumber)) + 1;
  };

  const login = (identifier: string, password: string): { success: boolean; error?: string } => {
    const cleanId = identifier.trim().toLowerCase();
    const cleanPass = password.trim();

    if (!cleanId) {
      return { success: false, error: 'Username wajib diisi sebelum masuk.' };
    }
    if (!cleanPass) {
      return { success: false, error: 'Password tidak boleh kosong.' };
    }

    const matched = state.users.find(
      (u) =>
        u.username.toLowerCase() === cleanId ||
        u.email.toLowerCase() === cleanId
    );
    if (!matched) {
      return {
        success: false,
        error: 'Username tidak ditemukan. Periksa kembali akun Anda.',
      };
    }
    if (matched.password !== password) {
      return {
        success: false,
        error: 'Password salah. Silakan coba kembali.',
      };
    }
    if (!matched.active) {
      return {
        success: false,
        error: 'Akun ini sedang dinonaktifkan. Hubungi Admin / Manager.',
      };
    }
    setState((prev) => ({ ...prev, currentUserId: matched.id }));
    setActiveModule('dashboard');
    setSelectedPondId(null);
    setAccessAlert(null);
    setToastMessage(`Selamat datang, ${matched.name}.`);
    return { success: true };
  };

  const logout = () => {
    setState((prev) => ({ ...prev, currentUserId: null }));
    setActiveModule('dashboard');
    setSelectedPondId(null);
    setAccessAlert(null);
  };

  const navigate = (moduleId: ModuleId, options?: { pondId?: string | null }) => {
    if (!currentUser) return;
    if (!canAccessModule(currentUser.role, moduleId)) {
      setAccessAlert(
        'Akses dibatasi: Menu tersebut hanya dapat diakses oleh Admin / Manager.'
      );
      setActiveModule('dashboard');
      return;
    }
    setAccessAlert(null);
    if (options && 'pondId' in options) {
      setSelectedPondId(options.pondId ?? null);
    } else if (moduleId !== 'monitoring' && moduleId !== 'ponds') {
      setSelectedPondId(null);
    }
    setActiveModule(moduleId);
  };

  const addPond = (input: AddPondInput) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return { success: false, error: 'Hanya Admin / Manager yang dapat menambah kolam.' };
    }
    const nowIso = new Date().toISOString();
    const newPondId = `pond-${Date.now()}`;
    const hasInitialFish = input.operationalStatus === 'Aktif' && input.population > 0;
    const initialPeriodId = hasInitialFish ? `per-${Date.now()}` : null;

    const newPond: Pond = {
      id: newPondId,
      code: input.code.trim().toUpperCase(),
      name: input.name.trim(),
      type: input.type,
      location: input.location.trim(),
      stockingDate: input.stockingDate || nowIso.slice(0, 10),
      capacityKg: input.capacityKg,
      capacity: input.capacity,
      initialSeedCount: hasInitialFish ? input.initialSeedCount : 0,
      population: hasInitialFish ? input.population : 0,
      estimatedWeightKg: hasInitialFish ? input.estimatedWeightKg : 0,
      avgWeightGrams: input.avgWeightGrams,
      additionNotes: hasInitialFish
        ? 'Penebaran awal saat kolam dibuat'
        : 'Kolam siap untuk pengajuan periode baru',
      mortalityNotes: 'Belum ada kematian tercatat',
      harvestHistoryNote: 'Belum ada riwayat panen',
      fishStage: input.fishStage,
      status: 'Normal',
      operationalStatus: input.operationalStatus,
      activePeriodId: initialPeriodId,
      waterQuality: {
        ph: 7.2,
        tempC: 28.0,
        clarity: 'Jernih Hijau',
        cleanliness: 'Bersih',
        waterNotes: 'Kondisi awal air bersih.',
      },
      fishHealth: {
        activity: 'Aktif Merata',
        appetite: 'Sangat Baik',
        feedResponse: 'Responsif Cepat',
        physicalCondition: 'Sehat & Mulus',
        symptoms: 'Tidak ada kelainan',
        suspectedIssue: 'Tidak ada',
        officerNote: 'Kolam baru diinisialisasi.',
      },
      fishHealthNote: hasInitialFish
        ? 'Kolam baru diinisialisasi dalam kondisi normal.'
        : 'Kolam baru siap memulai periode budidaya pertama.',
      lastCheckedAt: nowIso,
      lastCheckedBy: currentUser.name,
    };

    const newPeriod: CultivationPeriod | null = initialPeriodId
      ? {
          id: initialPeriodId,
          pondId: newPondId,
          pondName: newPond.name,
          periodNumber: 1,
          status: input.fishStage === 'Siap Panen' ? 'Siap Panen' : 'Pembesaran',
          plannedStockingDate: newPond.stockingDate,
          startDate: newPond.stockingDate,
          endDate: null,
          seedSource: 'Penebaran Awal Kolam',
          initialSeedCount: input.initialSeedCount,
          estimatedFishCount: input.population,
          estimatedWeightKg: input.estimatedWeightKg,
          avgWeightGrams: input.avgWeightGrams,
          totalAddedFishCount: 0,
          totalMortalityCount: 0,
          totalHarvestedWeightKg: 0,
          totalHarvestedFishCount: 0,
          additionNotes: 'Penebaran awal Periode 1',
          mortalityNotes: 'Belum ada mortalitas',
          harvestNotes: 'Belum ada catatan panen',
          healthStatus: 'Normal',
          createdBy: currentUser.name,
          createdAt: nowIso,
        }
      : null;

    const initialBatch: StockBatch = {
      id: `stk-${Date.now()}`,
      pondId: newPondId,
      pondName: newPond.name,
      category: input.fishStage === 'Pembesaran' ? 'Bibit' : 'Konsumsi',
      sizeGrade: `Estimasi ${input.avgWeightGrams} g/ekor`,
      quantityEkor: input.population,
      weightKg: input.estimatedWeightKg,
      updatedAt: nowIso,
    };

    setState((prev) => ({
      ...prev,
      ponds: [newPond, ...prev.ponds],
      periods: newPeriod ? [newPeriod, ...prev.periods] : prev.periods,
      stockBatches: hasInitialFish ? [initialBatch, ...prev.stockBatches] : prev.stockBatches,
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Kolam',
        'Menambahkan kolam permanen baru',
        `${newPond.name} (${newPond.code}) di ${newPond.location}.`,
        newPondId,
        initialPeriodId ?? undefined
      ),
    }));
    setToastMessage(`${newPond.name} berhasil ditambahkan.`);
    return { success: true };
  };

  const updatePond = (pondId: string, patch: Partial<AddPondInput>) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return { success: false, error: 'Hanya Admin / Manager yang dapat mengubah data kolam.' };
    }
    const target = state.ponds.find((p) => p.id === pondId);
    if (!target) return { success: false, error: 'Kolam tidak ditemukan.' };

    setState((prev) => ({
      ...prev,
      ponds: prev.ponds.map((p) =>
        p.id === pondId
          ? {
              ...p,
              ...patch,
              code: patch.code ? patch.code.trim().toUpperCase() : p.code,
              name: patch.name ? patch.name.trim() : p.name,
              location: patch.location ? patch.location.trim() : p.location,
            }
          : p
      ),
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Kolam',
        'Memperbarui informasi kolam',
        `Memperbarui data ${patch.name ?? target.name}.`,
        pondId
      ),
    }));
    setToastMessage(`Data ${patch.name ?? target.name} diperbarui.`);
    return { success: true };
  };

  const deletePond = (pondId: string) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return { success: false, error: 'Hanya Admin / Manager yang dapat menghapus kolam.' };
    }
    const target = state.ponds.find((p) => p.id === pondId);
    if (!target) return { success: false, error: 'Kolam tidak ditemukan.' };

    setState((prev) => ({
      ...prev,
      ponds: prev.ponds.filter((p) => p.id !== pondId),
      periods: prev.periods.filter((per) => per.pondId !== pondId),
      harvestRecords: prev.harvestRecords.filter((h) => h.pondId !== pondId),
      periodRequests: prev.periodRequests.filter((r) => r.pondId !== pondId),
      monitoringLogs: prev.monitoringLogs.filter((l) => l.pondId !== pondId),
      users: prev.users.map((u) => ({
        ...u,
        assignedPondIds: u.assignedPondIds.filter((id) => id !== pondId),
      })),
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Kolam',
        'Menghapus data kolam',
        `${target.name} (${target.code}) dihapus dari daftar kolam.`
      ),
    }));
    if (selectedPondId === pondId) {
      setSelectedPondId(null);
    }
    setToastMessage(`${target.name} telah dihapus.`);
    return { success: true };
  };

  const updatePondOperationalStatus = (
    pondId: string,
    status: PondOperationalStatus
  ) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return { success: false, error: 'Hanya Admin / Manager yang dapat mengubah status kolam.' };
    }
    const target = state.ponds.find((p) => p.id === pondId);
    if (!target) return { success: false, error: 'Kolam tidak ditemukan.' };
    const activePeriod = getActivePeriodForPond(state.periods, pondId);
    if (activePeriod && status === 'Pasca Panen') {
      return {
        success: false,
        error: 'Tidak dapat masuk Pasca Panen karena masih ada periode budidaya aktif.',
      };
    }

    setState((prev) => ({
      ...prev,
      ponds: prev.ponds.map((p) =>
        p.id === pondId ? { ...p, operationalStatus: status } : p
      ),
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Kolam',
        `Status kolam ${target.name}: ${status}`,
        `Status operasional ${target.name} diperbarui menjadi ${status}.`,
        pondId
      ),
    }));
    setToastMessage(`Status ${target.name} diubah menjadi ${status}.`);
    return { success: true };
  };

  const addMonitoringLog = (input: AddMonitoringInput) => {
    if (!currentUser) return { success: false, error: 'Sesi login tidak valid.' };
    if (!canAccessPond(currentUser, input.pondId)) {
      return {
        success: false,
        error: 'Anda tidak memiliki akses ke kolam ini.',
      };
    }
    const pond = state.ponds.find((p) => p.id === input.pondId);
    if (!pond) return { success: false, error: 'Kolam tidak ditemukan.' };
    const activePeriod = getActivePeriodForPond(state.periods, pond.id);
    if (!activePeriod) {
      return {
        success: false,
        error:
          'Kolam belum memiliki periode budidaya aktif. Ajukan atau mulai periode baru terlebih dahulu.',
      };
    }
    if (
      activePeriod.status === 'Menunggu Penebaran' ||
      activePeriod.status === 'Persiapan'
    ) {
      return {
        success: false,
        error: `Periode ${activePeriod.periodNumber} masih berstatus ${activePeriod.status}. Konfirmasi penebaran terlebih dahulu sebelum monitoring ikan.`,
      };
    }

    const recordedAt = input.recordedAt || new Date().toISOString();
    const newLog: MonitoringLog = {
      id: `mon-${Date.now()}`,
      pondId: pond.id,
      pondName: pond.name,
      periodId: activePeriod.id,
      periodNumber: activePeriod.periodNumber,
      recordedAt,
      recordedBy: currentUser.name,
      ph: input.ph,
      tempC: input.tempC,
      waterCondition: input.waterCondition,
      waterCleanliness: input.waterCleanliness,
      fishActivity: input.fishActivity,
      fishAppetite: input.fishAppetite,
      feedResponse: input.feedResponse,
      physicalCondition: input.physicalCondition,
      symptoms: input.symptoms.trim() || 'Tidak ada kelainan terlihat',
      suspectedIssue: input.suspectedIssue.trim() || 'Tidak ada',
      mortalityCount: input.mortalityCount,
      feedGivenKg: input.feedGivenKg,
      notes: input.notes.trim() || 'Pemeriksaan rutin kolam.',
      statusResult: input.statusResult,
    };

    // Perhitungan populasi (ekor) dan berat (kg) dilakukan secara terpisah:
    // Mortalitas hanya mengurangi populasi ekor & catatan kematian (bukan hasil panen).
    const nextPopulation = Math.max(
      0,
      activePeriod.estimatedFishCount - input.mortalityCount
    );
    const nextTotalMortality =
      activePeriod.totalMortalityCount + input.mortalityCount;

    setState((prev) => {
      const updatedPeriods = prev.periods.map((per) =>
        per.id === activePeriod.id
          ? {
              ...per,
              estimatedFishCount: nextPopulation,
              totalMortalityCount: nextTotalMortality,
              mortalityNotes:
                input.mortalityCount > 0
                  ? `Terakhir ditemukan ${input.mortalityCount} ekor mati (total siklus: ${nextTotalMortality} ekor)`
                  : per.mortalityNotes,
              healthStatus: input.statusResult,
            }
          : per
      );

      const updatedPonds = prev.ponds.map((p) =>
        p.id === pond.id
          ? {
              ...p,
              population: nextPopulation,
              mortalityNotes:
                input.mortalityCount > 0
                  ? `Terakhir ditemukan ${input.mortalityCount} ekor mati (total siklus: ${nextTotalMortality} ekor)`
                  : p.mortalityNotes,
              status: input.statusResult,
              waterQuality: {
                ph: input.ph,
                tempC: input.tempC,
                clarity: input.waterCondition,
                cleanliness: input.waterCleanliness,
                waterNotes: input.notes.trim() || p.waterQuality.waterNotes,
              },
              fishHealth: {
                activity: input.fishActivity,
                appetite: input.fishAppetite,
                feedResponse: input.feedResponse,
                physicalCondition: input.physicalCondition,
                symptoms: input.symptoms.trim() || 'Tidak ada kelainan terlihat',
                suspectedIssue: input.suspectedIssue.trim() || 'Tidak ada',
                officerNote: input.notes.trim() || 'Pemeriksaan rutin.',
              },
              fishHealthNote:
                input.notes.trim() ||
                `${input.fishActivity}, nafsu makan ${input.fishAppetite.toLowerCase()}`,
              lastCheckedAt: recordedAt,
              lastCheckedBy: currentUser.name,
            }
          : p
      );

      let nextBatches = prev.stockBatches;
      let nextMovements = prev.stockMovements;
      if (input.mortalityCount > 0) {
        const batch = prev.stockBatches.find((b) => b.pondId === pond.id);
        if (batch) {
          nextBatches = prev.stockBatches.map((b) =>
            b.id === batch.id
              ? {
                  ...b,
                  quantityEkor: Math.max(0, b.quantityEkor - input.mortalityCount),
                  updatedAt: recordedAt,
                }
              : b
          );
          nextMovements = [
            {
              id: `mov-mort-${Date.now()}`,
              batchId: batch.id,
              pondId: pond.id,
              pondName: pond.name,
              periodId: activePeriod.id,
              direction: 'KELUAR',
              reason: 'Mortalitas',
              quantityEkor: input.mortalityCount,
              weightKg: 0,
              note: `Mortalitas Periode ${activePeriod.periodNumber} (bukan panen)`,
              recordedBy: currentUser.name,
              recordedAt,
            },
            ...prev.stockMovements,
          ];
        }
      }

      return {
        ...prev,
        periods: updatedPeriods,
        ponds: updatedPonds,
        stockBatches: nextBatches,
        stockMovements: nextMovements,
        monitoringLogs: [newLog, ...prev.monitoringLogs],
        activityLogs: appendActivity(
          prev,
          currentUser,
          'Monitoring',
          `Pemeriksaan ${pond.name} — Periode ${activePeriod.periodNumber} (${input.statusResult})`,
          `Suhu ${input.tempC}°C, pH ${input.ph}, ${input.waterCondition}, ${input.fishActivity}${
            input.mortalityCount > 0 ? `, kematian ${input.mortalityCount} ekor` : ''
          }.`,
          pond.id,
          activePeriod.id
        ),
      };
    });

    setToastMessage(`Catatan monitoring ${pond.name} (Periode ${activePeriod.periodNumber}) disimpan.`);
    return { success: true };
  };

  const updateMonitoringLog = (logId: string, input: AddMonitoringInput) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return {
        success: false,
        error: 'Hanya Admin / Manager yang dapat mengubah catatan monitoring.',
      };
    }
    const existing = state.monitoringLogs.find((l) => l.id === logId);
    if (!existing) return { success: false, error: 'Catatan monitoring tidak ditemukan.' };
    const parentPeriod = state.periods.find((p) => p.id === existing.periodId);
    if (parentPeriod?.status === 'Selesai') {
      return {
        success: false,
        error: 'Periode sudah selesai dan bersifat read-only. Gunakan fungsi Koreksi Historis Manager jika diperlukan.',
      };
    }
    const pond = state.ponds.find((p) => p.id === existing.pondId);

    setState((prev) => ({
      ...prev,
      monitoringLogs: prev.monitoringLogs.map((l) =>
        l.id === logId
          ? {
              ...l,
              recordedAt: input.recordedAt || l.recordedAt,
              ph: input.ph,
              tempC: input.tempC,
              waterCondition: input.waterCondition,
              waterCleanliness: input.waterCleanliness,
              fishActivity: input.fishActivity,
              fishAppetite: input.fishAppetite,
              feedResponse: input.feedResponse,
              physicalCondition: input.physicalCondition,
              symptoms: input.symptoms.trim() || 'Tidak ada kelainan terlihat',
              suspectedIssue: input.suspectedIssue.trim() || 'Tidak ada',
              mortalityCount: input.mortalityCount,
              feedGivenKg: input.feedGivenKg,
              statusResult: input.statusResult,
              notes: input.notes.trim() || l.notes,
            }
          : l
      ),
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Monitoring',
        `Mengubah catatan monitoring ${pond?.name ?? existing.pondName}`,
        `Status diperbarui menjadi ${input.statusResult} (Suhu ${input.tempC}°C, pH ${input.ph}).`,
        existing.pondId,
        existing.periodId
      ),
    }));
    setToastMessage('Catatan monitoring berhasil diperbarui.');
    return { success: true };
  };

  const deleteMonitoringLog = (logId: string) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return {
        success: false,
        error: 'Hanya Admin / Manager yang dapat menghapus catatan monitoring.',
      };
    }
    const target = state.monitoringLogs.find((l) => l.id === logId);
    if (!target) return { success: false, error: 'Catatan tidak ditemukan.' };
    const parentPeriod = state.periods.find((p) => p.id === target.periodId);
    if (parentPeriod?.status === 'Selesai') {
      return {
        success: false,
        error: 'Catatan pada periode yang sudah selesai bersifat read-only.',
      };
    }

    setState((prev) => ({
      ...prev,
      monitoringLogs: prev.monitoringLogs.filter((l) => l.id !== logId),
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Monitoring',
        `Menghapus catatan monitoring ${target.pondName}`,
        `Menghapus log pemeriksaan tanggal ${target.recordedAt} oleh ${target.recordedBy}.`,
        target.pondId,
        target.periodId
      ),
    }));
    setToastMessage('Catatan monitoring telah dihapus.');
    return { success: true };
  };

  const applyConfirmedHarvestToState = (
    prev: PersistedState,
    harvest: HarvestRecord,
    confirmer: UserAccount,
    nowIso: string
  ): PersistedState => {
    const period = prev.periods.find((p) => p.id === harvest.periodId);
    const pond = prev.ponds.find((p) => p.id === harvest.pondId);
    if (!period || !pond) return prev;

    const isFullHarvest = harvest.harvestType === 'Panen Seluruhnya';
    const nextHarvestWeight = Number(
      (period.totalHarvestedWeightKg + harvest.weightKg).toFixed(1)
    );
    const addedHarvestFish = harvest.fishCount ?? 0;
    const nextHarvestFish = period.totalHarvestedFishCount + addedHarvestFish;

    // Populasi dan berat dihitung secara terpisah
    const nextEstFishCount = isFullHarvest
      ? 0
      : harvest.fishCount !== null
        ? Math.max(0, period.estimatedFishCount - harvest.fishCount)
        : period.estimatedFishCount;
    const nextEstWeightKg = isFullHarvest
      ? 0
      : Math.max(0, Number((period.estimatedWeightKg - harvest.weightKg).toFixed(1)));

    const nextPeriodStatus: PeriodStatus = isFullHarvest
      ? 'Selesai'
      : period.status === 'Pembesaran'
        ? 'Panen'
        : period.status;

    // Prevent duplicate stock entry via stockMovementId check
    let nextBatches = prev.stockBatches;
    let nextMovements = prev.stockMovements;
    let linkedMovementId = harvest.stockMovementId ?? null;

    if (!linkedMovementId) {
      const existingBatch = prev.stockBatches.find((b) => b.pondId === pond.id);
      const batchId = existingBatch ? existingBatch.id : `stk-harv-${Date.now()}`;
      const newMovId = `mov-harv-${Date.now()}`;
      linkedMovementId = newMovId;

      if (existingBatch) {
        nextBatches = prev.stockBatches.map((b) =>
          b.id === existingBatch.id
            ? {
                ...b,
                quantityEkor: isFullHarvest
                  ? 0
                  : harvest.fishCount !== null
                    ? Math.max(0, b.quantityEkor - harvest.fishCount)
                    : b.quantityEkor,
                weightKg: isFullHarvest
                  ? 0
                  : Math.max(0, Number((b.weightKg - harvest.weightKg).toFixed(1))),
                updatedAt: nowIso,
              }
            : b
        );
      }

      nextMovements = [
        {
          id: newMovId,
          batchId,
          pondId: pond.id,
          pondName: pond.name,
          periodId: period.id,
          harvestId: harvest.id,
          direction: 'KELUAR',
          reason:
            harvest.harvestType === 'Panen Seluruhnya'
              ? 'Panen Seluruhnya'
              : 'Panen Sebagian',
          quantityEkor: addedHarvestFish,
          weightKg: harvest.weightKg,
          note: `${harvest.harvestType} Periode ${period.periodNumber} (${harvest.weightKg} kg${
            harvest.fishCount !== null ? `, ${harvest.fishCount} ekor` : ''
          }) — ${harvest.notes}`,
          recordedBy: confirmer.name,
          recordedAt: nowIso,
        },
        ...prev.stockMovements,
      ];
    }

    const updatedHarvestRecord: HarvestRecord = {
      ...harvest,
      confirmationStatus: 'Dikonfirmasi',
      confirmedBy: confirmer.name,
      confirmedAt: nowIso,
      stockMovementId: linkedMovementId,
    };

    const existingIndex = prev.harvestRecords.findIndex((h) => h.id === harvest.id);
    const updatedHarvestRecords =
      existingIndex >= 0
        ? prev.harvestRecords.map((h) => (h.id === harvest.id ? updatedHarvestRecord : h))
        : [updatedHarvestRecord, ...prev.harvestRecords];

    const harvestNoteLine = `${harvest.harvestType} ${harvest.weightKg} kg${
      harvest.fishCount !== null ? ` (${harvest.fishCount} ekor)` : ''
    } — Total panen periode: ${nextHarvestWeight} kg`;

    return {
      ...prev,
      harvestRecords: updatedHarvestRecords,
      stockBatches: nextBatches,
      stockMovements: nextMovements,
      periods: prev.periods.map((per) =>
        per.id === period.id
          ? {
              ...per,
              status: nextPeriodStatus,
              endDate: isFullHarvest ? harvest.harvestDate.slice(0, 10) : per.endDate,
              estimatedFishCount: nextEstFishCount,
              estimatedWeightKg: nextEstWeightKg,
              totalHarvestedWeightKg: nextHarvestWeight,
              totalHarvestedFishCount: nextHarvestFish,
              harvestNotes: harvestNoteLine,
              closedBy: isFullHarvest ? confirmer.name : per.closedBy,
              closedAt: isFullHarvest ? nowIso : per.closedAt,
            }
          : per
      ),
      ponds: prev.ponds.map((p) =>
        p.id === pond.id
          ? {
              ...p,
              operationalStatus: isFullHarvest ? 'Pasca Panen' : p.operationalStatus,
              activePeriodId: isFullHarvest ? null : p.activePeriodId,
              population: nextEstFishCount,
              estimatedWeightKg: nextEstWeightKg,
              harvestHistoryNote: harvestNoteLine,
              fishHealthNote: isFullHarvest
                ? `Periode ${period.periodNumber} selesai dipanen (${nextHarvestWeight} kg). Kolam masuk status Pasca Panen.`
                : p.fishHealthNote,
            }
          : p
      ),
      activityLogs: appendActivity(
        prev,
        confirmer,
        'Panen',
        isFullHarvest
          ? `Panen Seluruhnya Dikonfirmasi — ${pond.name} Periode ${period.periodNumber} Selesai`
          : `Panen Sebagian — ${pond.name} Periode ${period.periodNumber}`,
        `${harvest.weightKg} kg${
          harvest.fishCount !== null ? ` (${harvest.fishCount} ekor)` : ''
        } dicatat & terintegrasi ke mutasi stok.${
          isFullHarvest ? ' Kolam beralih ke Pasca Panen.' : ''
        }`,
        pond.id,
        period.id
      ),
    };
  };

  const recordHarvest = (input: RecordHarvestInput) => {
    if (!currentUser) return { success: false, error: 'Sesi login tidak valid.' };
    if (!canAccessPond(currentUser, input.pondId)) {
      return { success: false, error: 'Anda tidak memiliki akses ke kolam ini.' };
    }
    const pond = state.ponds.find((p) => p.id === input.pondId);
    const period = state.periods.find(
      (per) => per.id === input.periodId && per.pondId === input.pondId
    );
    if (!pond || !period) {
      return { success: false, error: 'Kolam atau periode budidaya tidak ditemukan.' };
    }
    if (
      period.status === 'Selesai' ||
      period.status === 'Menunggu Penebaran' ||
      period.status === 'Persiapan'
    ) {
      return {
        success: false,
        error: `Panen hanya dapat dicatat pada periode budidaya aktif yang sudah ditebar (status saat ini: ${period.status}).`,
      };
    }
    if (input.weightKg <= 0) {
      return { success: false, error: 'Berat panen (kg) harus lebih dari 0.' };
    }
    if (input.fishCount !== null && input.fishCount < 0) {
      return { success: false, error: 'Jumlah ekor tidak boleh negatif.' };
    }

    const nowIso = new Date().toISOString();
    const isManager = canManagePonds(currentUser.role);
    const needsManagerConfirmation =
      input.harvestType === 'Panen Seluruhnya' && !isManager;

    const newHarvest: HarvestRecord = {
      id: `harv-${Date.now()}`,
      pondId: pond.id,
      pondName: pond.name,
      periodId: period.id,
      periodNumber: period.periodNumber,
      harvestType: input.harvestType,
      harvestDate: input.harvestDate || nowIso,
      fishCount: input.fishCount,
      weightKg: Number(input.weightKg.toFixed(1)),
      officerName: currentUser.name,
      notes: input.notes.trim() || `${input.harvestType} oleh ${currentUser.name}`,
      confirmationStatus: needsManagerConfirmation
        ? 'Menunggu Konfirmasi'
        : 'Dikonfirmasi',
      stockMovementId: null,
    };

    if (needsManagerConfirmation) {
      setState((prev) => ({
        ...prev,
        harvestRecords: [newHarvest, ...prev.harvestRecords],
        periods: prev.periods.map((per) =>
          per.id === period.id ? { ...per, status: 'Panen' } : per
        ),
        activityLogs: appendActivity(
          prev,
          currentUser,
          'Panen',
          `Pengajuan Penutupan Panen Seluruhnya — ${pond.name} Periode ${period.periodNumber}`,
          `${newHarvest.weightKg} kg dicatat oleh ${currentUser.name}, menunggu konfirmasi Manager untuk menutup periode.`,
          pond.id,
          period.id
        ),
      }));
      setToastMessage(
        `Panen seluruhnya ${pond.name} dicatat — menunggu konfirmasi Manager untuk menutup Periode ${period.periodNumber}.`
      );
      return { success: true };
    }

    setState((prev) => applyConfirmedHarvestToState(prev, newHarvest, currentUser, nowIso));
    setToastMessage(
      input.harvestType === 'Panen Seluruhnya'
        ? `Panen seluruhnya ${pond.name} dikonfirmasi — Periode ${period.periodNumber} selesai.`
        : `Panen sebagian ${input.weightKg} kg pada ${pond.name} berhasil dicatat.`
    );
    return { success: true };
  };

  const confirmHarvestRecord = (harvestId: string) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return {
        success: false,
        error: 'Hanya Admin / Manager yang dapat mengonfirmasi hasil panen.',
      };
    }
    const target = state.harvestRecords.find((h) => h.id === harvestId);
    if (!target) return { success: false, error: 'Catatan panen tidak ditemukan.' };
    if (target.confirmationStatus === 'Dikonfirmasi') {
      return { success: false, error: 'Catatan panen ini sudah dikonfirmasi sebelumnya.' };
    }

    const nowIso = new Date().toISOString();
    setState((prev) => applyConfirmedHarvestToState(prev, target, currentUser, nowIso));
    setToastMessage(
      `Panen ${target.pondName} (Periode ${target.periodNumber}) dikonfirmasi dan periode ditutup.`
    );
    return { success: true };
  };

  const submitPeriodRequest = (input: SubmitPeriodRequestInput) => {
    if (!currentUser) return { success: false, error: 'Sesi login tidak valid.' };
    if (!canAccessPond(currentUser, input.pondId)) {
      return { success: false, error: 'Anda tidak memiliki akses ke kolam ini.' };
    }
    const pond = state.ponds.find((p) => p.id === input.pondId);
    if (!pond) return { success: false, error: 'Kolam tidak ditemukan.' };
    if (pond.operationalStatus === 'Nonaktif') {
      return { success: false, error: 'Kolam berstatus Nonaktif.' };
    }
    const activePeriod = getActivePeriodForPond(state.periods, pond.id);
    if (activePeriod) {
      return {
        success: false,
        error: `Kolam masih memiliki Periode ${activePeriod.periodNumber} (${activePeriod.status}). Satu kolam hanya boleh memiliki satu periode aktif.`,
      };
    }
    const existingPending = state.periodRequests.find(
      (r) => r.pondId === pond.id && r.status === 'Menunggu Persetujuan'
    );
    if (existingPending) {
      return {
        success: false,
        error: `Sudah ada pengajuan Periode ${existingPending.proposedPeriodNumber} yang menunggu persetujuan Manager.`,
      };
    }
    if (input.seedCount <= 0) {
      return { success: false, error: 'Jumlah bibit harus lebih dari 0.' };
    }
    if (!input.seedSource.trim()) {
      return { success: false, error: 'Sumber bibit wajib diisi.' };
    }

    const nextNum = getNextPeriodNumber(state.periods, pond.id);
    const nowIso = new Date().toISOString();
    const newReq: PeriodStartRequest = {
      id: `req-${Date.now()}`,
      pondId: pond.id,
      pondName: pond.name,
      proposedPeriodNumber: nextNum,
      seedCount: input.seedCount,
      initialWeightKg: Math.max(1, input.initialWeightKg),
      plannedStockingDate: input.plannedStockingDate,
      seedSource: input.seedSource.trim(),
      notes: input.notes.trim() || 'Pengajuan siklus budidaya baru.',
      requestedBy: currentUser.name,
      requestedAt: nowIso,
      status: 'Menunggu Persetujuan',
    };

    setState((prev) => ({
      ...prev,
      periodRequests: [newReq, ...prev.periodRequests],
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Periode',
        `Pengajuan Periode ${nextNum} — ${pond.name}`,
        `Mengajukan ${input.seedCount} bibit (${input.seedSource.trim()}) untuk rencana tebar ${input.plannedStockingDate}.`,
        pond.id
      ),
    }));
    setToastMessage(`Pengajuan Periode ${nextNum} untuk ${pond.name} dikirim ke Manager.`);
    return { success: true };
  };

  const reviewPeriodRequest = (
    requestId: string,
    approve: boolean,
    reviewNote: string
  ) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return {
        success: false,
        error: 'Hanya Admin / Manager yang dapat menyetujui atau menolak pengajuan periode.',
      };
    }
    const req = state.periodRequests.find((r) => r.id === requestId);
    if (!req) return { success: false, error: 'Pengajuan tidak ditemukan.' };
    if (req.status !== 'Menunggu Persetujuan') {
      return { success: false, error: 'Pengajuan ini sudah diproses sebelumnya.' };
    }
    const pond = state.ponds.find((p) => p.id === req.pondId);
    if (!pond) return { success: false, error: 'Kolam tidak ditemukan.' };

    const nowIso = new Date().toISOString();

    if (!approve) {
      setState((prev) => ({
        ...prev,
        periodRequests: prev.periodRequests.map((r) =>
          r.id === req.id
            ? {
                ...r,
                status: 'Ditolak',
                reviewedBy: currentUser.name,
                reviewedAt: nowIso,
                reviewNote: reviewNote.trim() || 'Ditolak oleh Manager.',
              }
            : r
        ),
        activityLogs: appendActivity(
          prev,
          currentUser,
          'Periode',
          `Pengajuan Periode ${req.proposedPeriodNumber} (${pond.name}) Ditolak`,
          `Catatan Manager: ${reviewNote.trim() || 'Perlu penyesuaian kesiapan kolam.'}`,
          pond.id
        ),
      }));
      setToastMessage(`Pengajuan Periode ${req.proposedPeriodNumber} pada ${pond.name} ditolak.`);
      return { success: true };
    }

    const activePeriod = getActivePeriodForPond(state.periods, pond.id);
    if (activePeriod) {
      return {
        success: false,
        error: `Tidak dapat menyetujui karena ${pond.name} masih memiliki Periode ${activePeriod.periodNumber} yang aktif.`,
      };
    }

    const newPeriodId = `per-${Date.now()}`;
    const nextPeriodNumber = getNextPeriodNumber(state.periods, pond.id);
    const createdPeriod: CultivationPeriod = {
      id: newPeriodId,
      pondId: pond.id,
      pondName: pond.name,
      periodNumber: nextPeriodNumber,
      status: 'Menunggu Penebaran',
      plannedStockingDate: req.plannedStockingDate,
      startDate: null,
      endDate: null,
      seedSource: req.seedSource,
      initialSeedCount: req.seedCount,
      estimatedFishCount: 0,
      estimatedWeightKg: 0,
      avgWeightGrams: req.seedCount > 0 ? Math.round((req.initialWeightKg * 1000) / req.seedCount) : 10,
      totalAddedFishCount: 0,
      totalMortalityCount: 0,
      totalHarvestedWeightKg: 0,
      totalHarvestedFishCount: 0,
      additionNotes: `Disetujui dari pengajuan ${req.requestedBy}. Menunggu konfirmasi penebaran.`,
      mortalityNotes: 'Belum ada mortalitas',
      harvestNotes: 'Belum ada catatan panen',
      healthStatus: 'Normal',
      createdBy: currentUser.name,
      createdAt: nowIso,
    };

    setState((prev) => ({
      ...prev,
      periods: [createdPeriod, ...prev.periods],
      periodRequests: prev.periodRequests.map((r) =>
        r.id === req.id
          ? {
              ...r,
              status: 'Disetujui',
              reviewedBy: currentUser.name,
              reviewedAt: nowIso,
              reviewNote: reviewNote.trim() || 'Disetujui, silakan lanjutkan penebaran bibit.',
              createdPeriodId: newPeriodId,
            }
          : r
      ),
      ponds: prev.ponds.map((p) =>
        p.id === pond.id
          ? {
              ...p,
              operationalStatus: 'Persiapan',
              activePeriodId: newPeriodId,
              additionNotes: `Periode ${nextPeriodNumber} disetujui (Menunggu Penebaran)`,
              fishHealthNote: `Periode ${nextPeriodNumber} berstatus Menunggu Penebaran (${req.seedCount} bibit).`,
            }
          : p
      ),
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Periode',
        `Periode ${nextPeriodNumber} ${pond.name} Disetujui (Menunggu Penebaran)`,
        `Pengajuan ${req.requestedBy} disetujui. Rencana tebar ${req.seedCount} ekor pada ${req.plannedStockingDate}.`,
        pond.id,
        newPeriodId
      ),
    }));

    setToastMessage(
      `Periode ${nextPeriodNumber} ${pond.name} disetujui (status: Menunggu Penebaran).`
    );
    return { success: true };
  };

  const applyStockingConfirmation = (
    prev: PersistedState,
    pond: Pond,
    period: CultivationPeriod,
    actor: UserAccount,
    actualDate: string,
    actualSeedCount: number,
    actualInitialWeightKg: number,
    seedSource: string,
    notes: string,
    nowIso: string
  ): PersistedState => {
    const avgGrams =
      actualSeedCount > 0
        ? Math.max(1, Math.round((actualInitialWeightKg * 1000) / actualSeedCount))
        : 10;

    const existingBatch = prev.stockBatches.find((b) => b.pondId === pond.id);
    const batchId = existingBatch ? existingBatch.id : `stk-${Date.now()}`;
    const updatedBatches = existingBatch
      ? prev.stockBatches.map((b) =>
          b.id === existingBatch.id
            ? {
                ...b,
                category: 'Bibit' as StockCategory,
                sizeGrade: `Bibit Tebar (${avgGrams} g/ekor)`,
                quantityEkor: actualSeedCount,
                weightKg: Number(actualInitialWeightKg.toFixed(1)),
                updatedAt: nowIso,
              }
            : b
        )
      : [
          {
            id: batchId,
            pondId: pond.id,
            pondName: pond.name,
            category: 'Bibit' as StockCategory,
            sizeGrade: `Bibit Tebar (${avgGrams} g/ekor)`,
            quantityEkor: actualSeedCount,
            weightKg: Number(actualInitialWeightKg.toFixed(1)),
            updatedAt: nowIso,
          },
          ...prev.stockBatches,
        ];

    const movement: StockMovement = {
      id: `mov-tebar-${Date.now()}`,
      batchId,
      pondId: pond.id,
      pondName: pond.name,
      periodId: period.id,
      direction: 'MASUK',
      reason: 'Tebar Bibit',
      quantityEkor: actualSeedCount,
      weightKg: Number(actualInitialWeightKg.toFixed(1)),
      note: `Penebaran Periode ${period.periodNumber} (${seedSource})${
        notes.trim() ? ` — ${notes.trim()}` : ''
      }`,
      recordedBy: actor.name,
      recordedAt: nowIso,
    };

    return {
      ...prev,
      stockBatches: updatedBatches,
      stockMovements: [movement, ...prev.stockMovements],
      periods: prev.periods.map((per) =>
        per.id === period.id
          ? {
              ...per,
              status: 'Pembesaran',
              startDate: actualDate,
              seedSource: seedSource.trim() || per.seedSource,
              initialSeedCount: actualSeedCount,
              estimatedFishCount: actualSeedCount,
              estimatedWeightKg: Number(actualInitialWeightKg.toFixed(1)),
              avgWeightGrams: avgGrams,
              additionNotes: `Penebaran dikonfirmasi ${actualDate}: ${actualSeedCount} ekor (${actualInitialWeightKg} kg) dari ${seedSource}`,
              mortalityNotes: 'Belum ada mortalitas pada periode ini',
              harvestNotes: 'Belum ada catatan panen pada periode ini',
            }
          : per
      ),
      ponds: prev.ponds.map((p) =>
        p.id === pond.id
          ? {
              ...p,
              operationalStatus: 'Aktif',
              activePeriodId: period.id,
              fishStage: 'Pembesaran',
              status: 'Normal',
              stockingDate: actualDate,
              initialSeedCount: actualSeedCount,
              population: actualSeedCount,
              estimatedWeightKg: Number(actualInitialWeightKg.toFixed(1)),
              avgWeightGrams: avgGrams,
              additionNotes: `Penebaran Periode ${period.periodNumber}: ${actualSeedCount} ekor (${seedSource})`,
              mortalityNotes: 'Belum ada mortalitas pada periode ini',
              harvestHistoryNote: 'Belum ada catatan panen pada periode ini',
              fishHealthNote: `Periode ${period.periodNumber} aktif sejak ${actualDate}. ${
                notes.trim() || 'Bibit ditebar dalam kondisi sehat.'
              }`,
              lastCheckedAt: nowIso,
              lastCheckedBy: actor.name,
            }
          : p
      ),
      activityLogs: appendActivity(
        prev,
        actor,
        'Periode',
        `Penebaran Dikonfirmasi — ${pond.name} Periode ${period.periodNumber} Aktif`,
        `${actualSeedCount} bibit (${actualInitialWeightKg} kg) ditebar dari ${seedSource}.`,
        pond.id,
        period.id
      ),
    };
  };

  const createDirectPeriod = (input: CreateDirectPeriodInput) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return {
        success: false,
        error: 'Hanya Admin / Manager yang dapat membuat periode budidaya langsung.',
      };
    }
    const pond = state.ponds.find((p) => p.id === input.pondId);
    if (!pond) return { success: false, error: 'Kolam tidak ditemukan.' };
    if (pond.operationalStatus === 'Nonaktif') {
      return { success: false, error: 'Aktifkan status kolam terlebih dahulu.' };
    }
    const activePeriod = getActivePeriodForPond(state.periods, pond.id);
    if (activePeriod) {
      return {
        success: false,
        error: `Kolam sudah memiliki Periode ${activePeriod.periodNumber} yang masih berjalan.`,
      };
    }
    if (input.seedCount <= 0 || input.initialWeightKg <= 0) {
      return { success: false, error: 'Jumlah bibit dan berat awal harus lebih dari 0.' };
    }

    const nowIso = new Date().toISOString();
    const nextNum = getNextPeriodNumber(state.periods, pond.id);
    const newPeriodId = `per-${Date.now()}`;
    const newPeriod: CultivationPeriod = {
      id: newPeriodId,
      pondId: pond.id,
      pondName: pond.name,
      periodNumber: nextNum,
      status: 'Menunggu Penebaran',
      plannedStockingDate: input.plannedStockingDate,
      startDate: null,
      endDate: null,
      seedSource: input.seedSource.trim() || 'Pembenihan Internal',
      initialSeedCount: input.seedCount,
      estimatedFishCount: 0,
      estimatedWeightKg: 0,
      avgWeightGrams: Math.max(1, Math.round((input.initialWeightKg * 1000) / input.seedCount)),
      totalAddedFishCount: 0,
      totalMortalityCount: 0,
      totalHarvestedWeightKg: 0,
      totalHarvestedFishCount: 0,
      additionNotes: input.notes.trim() || `Periode ${nextNum} dibuat oleh Manager.`,
      mortalityNotes: 'Belum ada mortalitas',
      harvestNotes: 'Belum ada catatan panen',
      healthStatus: 'Normal',
      createdBy: currentUser.name,
      createdAt: nowIso,
    };

    setState((prev) => {
      const withPeriod: PersistedState = {
        ...prev,
        periods: [newPeriod, ...prev.periods],
        ponds: prev.ponds.map((p) =>
          p.id === pond.id
            ? {
                ...p,
                operationalStatus: 'Persiapan',
                activePeriodId: newPeriodId,
                fishHealthNote: `Periode ${nextNum} dibuat (Menunggu Penebaran).`,
              }
            : p
        ),
      };

      if (input.confirmImmediately) {
        return applyStockingConfirmation(
          withPeriod,
          pond,
          newPeriod,
          currentUser,
          input.plannedStockingDate,
          input.seedCount,
          input.initialWeightKg,
          input.seedSource,
          input.notes,
          nowIso
        );
      }

      return {
        ...withPeriod,
        activityLogs: appendActivity(
          withPeriod,
          currentUser,
          'Periode',
          `Periode ${nextNum} Dibuat — ${pond.name} (Menunggu Penebaran)`,
          `Rencana tebar ${input.seedCount} bibit pada ${input.plannedStockingDate}.`,
          pond.id,
          newPeriodId
        ),
      };
    });

    setToastMessage(
      input.confirmImmediately
        ? `Periode ${nextNum} ${pond.name} aktif dan penebaran dikonfirmasi.`
        : `Periode ${nextNum} ${pond.name} dibuat (Menunggu Penebaran).`
    );
    return { success: true };
  };

  const confirmPeriodStocking = (input: ConfirmStockingInput) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return {
        success: false,
        error: 'Hanya Admin / Manager yang dapat mengonfirmasi penebaran bibit.',
      };
    }
    const period = state.periods.find((p) => p.id === input.periodId);
    if (!period) return { success: false, error: 'Periode tidak ditemukan.' };
    if (
      period.status !== 'Menunggu Penebaran' &&
      period.status !== 'Persiapan'
    ) {
      return {
        success: false,
        error: 'Penebaran hanya dikonfirmasi untuk periode berstatus Menunggu Penebaran / Persiapan.',
      };
    }
    const pond = state.ponds.find((p) => p.id === period.pondId);
    if (!pond) return { success: false, error: 'Kolam tidak ditemukan.' };
    if (input.actualSeedCount <= 0 || input.actualInitialWeightKg <= 0) {
      return { success: false, error: 'Jumlah bibit dan berat awal aktual harus lebih dari 0.' };
    }

    const nowIso = new Date().toISOString();
    setState((prev) =>
      applyStockingConfirmation(
        prev,
        pond,
        period,
        currentUser,
        input.actualStockingDate || nowIso.slice(0, 10),
        input.actualSeedCount,
        input.actualInitialWeightKg,
        input.seedSource || period.seedSource,
        input.notes,
        nowIso
      )
    );
    setToastMessage(
      `Penebaran Periode ${period.periodNumber} pada ${pond.name} dikonfirmasi — Periode kini Aktif.`
    );
    return { success: true };
  };

  const updateActivePeriodStatus = (
    periodId: string,
    status: Extract<PeriodStatus, 'Pembesaran' | 'Siap Panen' | 'Panen'>
  ) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return {
        success: false,
        error: 'Hanya Admin / Manager yang dapat mengubah tahap periode.',
      };
    }
    const period = state.periods.find((p) => p.id === periodId);
    if (!period) return { success: false, error: 'Periode tidak ditemukan.' };
    if (
      period.status === 'Selesai' ||
      period.status === 'Menunggu Penebaran' ||
      period.status === 'Persiapan'
    ) {
      return {
        success: false,
        error: 'Tahap periode hanya bisa diubah saat periode sedang berjalan aktif.',
      };
    }

    setState((prev) => ({
      ...prev,
      periods: prev.periods.map((per) =>
        per.id === periodId ? { ...per, status } : per
      ),
      ponds: prev.ponds.map((p) =>
        p.id === period.pondId
          ? {
              ...p,
              fishStage: status === 'Pembesaran' ? 'Pembesaran' : 'Siap Panen',
            }
          : p
      ),
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Periode',
        `Tahap Periode ${period.periodNumber} (${period.pondName}): ${status}`,
        `Status periode diubah dari ${period.status} menjadi ${status}.`,
        period.pondId,
        period.id
      ),
    }));
    setToastMessage(`Periode ${period.periodNumber} ${period.pondName} kini berstatus ${status}.`);
    return { success: true };
  };

  const correctCompletedPeriod = (input: CorrectHistoricalPeriodInput) => {
    if (!currentUser || !canManagePonds(currentUser.role)) {
      return {
        success: false,
        error: 'Koreksi data periode selesai hanya boleh dilakukan oleh Admin / Manager.',
      };
    }
    const period = state.periods.find((p) => p.id === input.periodId);
    if (!period) return { success: false, error: 'Periode tidak ditemukan.' };
    if (period.status !== 'Selesai') {
      return { success: false, error: 'Fungsi ini khusus untuk periode yang sudah selesai.' };
    }
    if (!input.reason.trim()) {
      return {
        success: false,
        error: 'Alasan perubahan wajib diisi untuk audit data historis.',
      };
    }

    const nowIso = new Date().toISOString();
    const correctionEntry: HistoricalCorrection = {
      id: `corr-${Date.now()}`,
      reason: input.reason.trim(),
      correctedBy: currentUser.name,
      correctedAt: nowIso,
      summary: `Total panen: ${input.totalHarvestedWeightKg} kg (${input.totalHarvestedFishCount} ekor), mortalitas: ${input.totalMortalityCount} ekor.`,
    };

    setState((prev) => ({
      ...prev,
      periods: prev.periods.map((per) =>
        per.id === period.id
          ? {
              ...per,
              totalHarvestedWeightKg: input.totalHarvestedWeightKg,
              totalHarvestedFishCount: input.totalHarvestedFishCount,
              totalMortalityCount: input.totalMortalityCount,
              harvestNotes: input.harvestNotes.trim() || per.harvestNotes,
              historicalCorrections: [
                correctionEntry,
                ...(per.historicalCorrections ?? []),
              ],
            }
          : per
      ),
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Periode',
        `Koreksi Historis Periode ${period.periodNumber} (${period.pondName})`,
        `Alasan: ${input.reason.trim()} · ${correctionEntry.summary}`,
        period.pondId,
        period.id
      ),
    }));
    setToastMessage(`Koreksi historis Periode ${period.periodNumber} tersimpan dengan log alasan.`);
    return { success: true };
  };

  const recordStockIn = (input: RecordStockInput) => {
    if (!currentUser) return { success: false, error: 'Sesi login tidak valid.' };
    if (!canAccessPond(currentUser, input.pondId)) {
      return { success: false, error: 'Anda tidak memiliki akses ke kolam ini.' };
    }
    const pond = state.ponds.find((p) => p.id === input.pondId);
    if (!pond) return { success: false, error: 'Kolam tidak ditemukan.' };
    if (input.quantityEkor <= 0 || input.weightKg <= 0) {
      return { success: false, error: 'Jumlah ekor dan berat (kg) harus lebih dari 0.' };
    }

    const nowIso = new Date().toISOString();
    const activePeriod = getActivePeriodForPond(state.periods, pond.id);

    setState((prev) => {
      const existingBatch = prev.stockBatches.find((b) => b.pondId === pond.id);
      const batchId = existingBatch ? existingBatch.id : `stk-${Date.now()}`;

      const updatedBatches = existingBatch
        ? prev.stockBatches.map((b) =>
            b.id === existingBatch.id
              ? {
                  ...b,
                  category: input.category,
                  sizeGrade: input.sizeGrade.trim() || b.sizeGrade,
                  quantityEkor: b.quantityEkor + input.quantityEkor,
                  weightKg: Number((b.weightKg + input.weightKg).toFixed(1)),
                  updatedAt: nowIso,
                }
              : b
          )
        : [
            {
              id: batchId,
              pondId: pond.id,
              pondName: pond.name,
              category: input.category,
              sizeGrade: input.sizeGrade.trim() || 'Ukuran Campuran',
              quantityEkor: input.quantityEkor,
              weightKg: Number(input.weightKg.toFixed(1)),
              updatedAt: nowIso,
            },
            ...prev.stockBatches,
          ];

      const movement: StockMovement = {
        id: `mov-${Date.now()}`,
        batchId,
        pondId: pond.id,
        pondName: pond.name,
        periodId: activePeriod?.id,
        direction: 'MASUK',
        reason: input.reason,
        quantityEkor: input.quantityEkor,
        weightKg: Number(input.weightKg.toFixed(1)),
        note: input.note.trim() || `${input.reason} ke ${pond.name}`,
        recordedBy: currentUser.name,
        recordedAt: nowIso,
      };

      return {
        ...prev,
        stockBatches: updatedBatches,
        stockMovements: [movement, ...prev.stockMovements],
        periods: activePeriod
          ? prev.periods.map((per) =>
              per.id === activePeriod.id
                ? {
                    ...per,
                    estimatedFishCount: per.estimatedFishCount + input.quantityEkor,
                    estimatedWeightKg: Number(
                      (per.estimatedWeightKg + input.weightKg).toFixed(1)
                    ),
                    totalAddedFishCount: per.totalAddedFishCount + input.quantityEkor,
                  }
                : per
            )
          : prev.periods,
        ponds: prev.ponds.map((p) =>
          p.id === pond.id
            ? {
                ...p,
                population: p.population + input.quantityEkor,
                estimatedWeightKg: Number((p.estimatedWeightKg + input.weightKg).toFixed(1)),
              }
            : p
        ),
        activityLogs: appendActivity(
          prev,
          currentUser,
          'Stok',
          `${input.reason} (+${input.quantityEkor} ekor)`,
          `Menambahkan ${input.quantityEkor} ekor (${input.weightKg} kg) ke ${pond.name}. ${input.note}`.trim(),
          pond.id,
          activePeriod?.id
        ),
      };
    });

    setToastMessage(`Stok masuk ke ${pond.name} berhasil dicatat.`);
    return { success: true };
  };

  const recordStockOut = (input: RecordStockInput) => {
    if (!currentUser) return { success: false, error: 'Sesi login tidak valid.' };
    if (!canAccessPond(currentUser, input.pondId)) {
      return { success: false, error: 'Anda tidak memiliki akses ke kolam ini.' };
    }
    const pond = state.ponds.find((p) => p.id === input.pondId);
    if (!pond) return { success: false, error: 'Kolam tidak ditemukan.' };
    const existingBatch = state.stockBatches.find((b) => b.pondId === pond.id);
    if (!existingBatch) {
      return { success: false, error: 'Batch stok pada kolam ini belum tersedia.' };
    }
    if (input.quantityEkor <= 0 || input.weightKg <= 0) {
      return { success: false, error: 'Jumlah ekor dan berat (kg) harus lebih dari 0.' };
    }
    if (input.quantityEkor > existingBatch.quantityEkor) {
      return {
        success: false,
        error: `Stok ekor tidak mencukupi (tersedia ${existingBatch.quantityEkor} ekor).`,
      };
    }

    const nowIso = new Date().toISOString();
    const activePeriod = getActivePeriodForPond(state.periods, pond.id);

    setState((prev) => {
      const movement: StockMovement = {
        id: `mov-${Date.now()}`,
        batchId: existingBatch.id,
        pondId: pond.id,
        pondName: pond.name,
        periodId: activePeriod?.id,
        direction: 'KELUAR',
        reason: input.reason,
        quantityEkor: input.quantityEkor,
        weightKg: Number(input.weightKg.toFixed(1)),
        note: input.note.trim() || `${input.reason} dari ${pond.name}`,
        recordedBy: currentUser.name,
        recordedAt: nowIso,
      };

      return {
        ...prev,
        stockBatches: prev.stockBatches.map((b) =>
          b.id === existingBatch.id
            ? {
                ...b,
                quantityEkor: Math.max(0, b.quantityEkor - input.quantityEkor),
                weightKg: Math.max(0, Number((b.weightKg - input.weightKg).toFixed(1))),
                updatedAt: nowIso,
              }
            : b
        ),
        stockMovements: [movement, ...prev.stockMovements],
        periods: activePeriod
          ? prev.periods.map((per) =>
              per.id === activePeriod.id
                ? {
                    ...per,
                    estimatedFishCount: Math.max(
                      0,
                      per.estimatedFishCount - input.quantityEkor
                    ),
                    estimatedWeightKg: Math.max(
                      0,
                      Number((per.estimatedWeightKg - input.weightKg).toFixed(1))
                    ),
                  }
                : per
            )
          : prev.periods,
        ponds: prev.ponds.map((p) =>
          p.id === pond.id
            ? {
                ...p,
                population: Math.max(0, p.population - input.quantityEkor),
                estimatedWeightKg: Math.max(
                  0,
                  Number((p.estimatedWeightKg - input.weightKg).toFixed(1))
                ),
              }
            : p
        ),
        activityLogs: appendActivity(
          prev,
          currentUser,
          'Stok',
          `Stok keluar: ${input.reason} (-${input.quantityEkor} ekor)`,
          `Mengurangi ${input.quantityEkor} ekor (${input.weightKg} kg) dari ${pond.name}. ${input.note}`.trim(),
          pond.id,
          activePeriod?.id
        ),
      };
    });

    setToastMessage(`Stok keluar dari ${pond.name} berhasil dicatat.`);
    return { success: true };
  };

  const createOrder = (input: CreateOrderInput) => {
    if (!currentUser || !canManageOrders(currentUser.role)) {
      return { success: false, error: 'Hanya Admin / Manager yang dapat membuat pesanan.' };
    }
    const pond = state.ponds.find((p) => p.id === input.pondId);
    if (!pond) return { success: false, error: 'Kolam sumber tidak ditemukan.' };
    if (input.weightKg <= 0 || input.pricePerKg <= 0) {
      return { success: false, error: 'Berat dan harga per kg harus lebih dari 0.' };
    }

    const nowIso = new Date().toISOString();
    const orderNumber = `ORD-2611-${String(state.orders.length + 2).padStart(2, '0')}`;
    const totalAmount = Math.round(input.weightKg * input.pricePerKg);

    const newOrder: CustomerOrder = {
      id: `ord-${Date.now()}`,
      orderNumber,
      customerName: input.customerName.trim(),
      customerPhone: input.customerPhone.trim(),
      customerAddress: input.customerAddress.trim(),
      pondId: pond.id,
      pondName: pond.name,
      sizeGrade: input.sizeGrade.trim(),
      weightKg: input.weightKg,
      pricePerKg: input.pricePerKg,
      totalAmount,
      status: 'Menunggu',
      orderDate: nowIso,
      deliveryDate: input.deliveryDate,
      paymentMethod: input.paymentMethod,
      notes: input.notes.trim(),
    };

    setState((prev) => ({
      ...prev,
      orders: [newOrder, ...prev.orders],
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Pesanan',
        `Pesanan baru ${orderNumber}`,
        `${newOrder.customerName} memesan ${newOrder.weightKg} kg dari ${pond.name}.`,
        pond.id
      ),
    }));
    setToastMessage(`Pesanan ${orderNumber} berhasil dibuat.`);
    return { success: true };
  };

  const updateOrderStatus = (orderId: string, nextStatus: OrderStatus) => {
    if (!currentUser || !canManageOrders(currentUser.role)) {
      return { success: false, error: 'Hanya Admin / Manager yang dapat mengubah status pesanan.' };
    }
    const order = state.orders.find((o) => o.id === orderId);
    if (!order) return { success: false, error: 'Pesanan tidak ditemukan.' };
    if (order.status === nextStatus) return { success: true };

    const nowIso = new Date().toISOString();
    const isCompleting = nextStatus === 'Selesai' && order.status !== 'Selesai';

    setState((prev) => {
      let nextRevenueEntries = prev.revenueEntries;
      let nextStockBatches = prev.stockBatches;
      let nextStockMovements = prev.stockMovements;
      let nextPonds = prev.ponds;
      let nextPeriods = prev.periods;

      if (isCompleting) {
        const alreadyRecorded = prev.revenueEntries.some(
          (r) => r.orderNumber === order.orderNumber
        );
        if (!alreadyRecorded) {
          const newRev: RevenueEntry = {
            id: `rev-${Date.now()}`,
            date: nowIso,
            orderNumber: order.orderNumber,
            customerName: order.customerName,
            weightKg: order.weightKg,
            amount: order.totalAmount,
            paymentMethod: order.paymentMethod,
            notes: `Panen ${order.pondName} (${order.weightKg} kg)`,
          };
          nextRevenueEntries = [newRev, ...prev.revenueEntries];
        }

        const batch = prev.stockBatches.find((b) => b.pondId === order.pondId);
        const pond = prev.ponds.find((p) => p.id === order.pondId);
        const avgGrams = pond?.avgWeightGrams ?? 110;
        const estEkor = Math.round((order.weightKg * 1000) / Math.max(50, avgGrams));
        const activePeriod = getActivePeriodForPond(prev.periods, order.pondId);

        if (batch) {
          const deductedEkor = Math.min(batch.quantityEkor, estEkor);
          nextStockBatches = prev.stockBatches.map((b) =>
            b.id === batch.id
              ? {
                  ...b,
                  quantityEkor: Math.max(0, b.quantityEkor - deductedEkor),
                  weightKg: Math.max(0, Number((b.weightKg - order.weightKg).toFixed(1))),
                  updatedAt: nowIso,
                }
              : b
          );
          nextPonds = prev.ponds.map((p) =>
            p.id === order.pondId
              ? {
                  ...p,
                  population: Math.max(0, p.population - deductedEkor),
                  estimatedWeightKg: Math.max(
                    0,
                    Number((p.estimatedWeightKg - order.weightKg).toFixed(1))
                  ),
                }
              : p
          );
          if (activePeriod) {
            nextPeriods = prev.periods.map((per) =>
              per.id === activePeriod.id
                ? {
                    ...per,
                    estimatedFishCount: Math.max(0, per.estimatedFishCount - deductedEkor),
                    estimatedWeightKg: Math.max(
                      0,
                      Number((per.estimatedWeightKg - order.weightKg).toFixed(1))
                    ),
                  }
                : per
            );
          }
          nextStockMovements = [
            {
              id: `mov-${Date.now()}`,
              batchId: batch.id,
              pondId: order.pondId,
              pondName: order.pondName,
              periodId: activePeriod?.id,
              direction: 'KELUAR',
              reason: 'Penjualan',
              quantityEkor: deductedEkor,
              weightKg: order.weightKg,
              note: `Otomatis dari penyelesaian pesanan ${order.orderNumber} (${order.customerName})`,
              recordedBy: currentUser.name,
              recordedAt: nowIso,
            },
            ...prev.stockMovements,
          ];
        }
      }

      return {
        ...prev,
        orders: prev.orders.map((o) => (o.id === orderId ? { ...o, status: nextStatus } : o)),
        revenueEntries: nextRevenueEntries,
        stockBatches: nextStockBatches,
        stockMovements: nextStockMovements,
        ponds: nextPonds,
        periods: nextPeriods,
        activityLogs: appendActivity(
          prev,
          currentUser,
          'Pesanan',
          `Status pesanan ${order.orderNumber}: ${nextStatus}`,
          `${order.customerName} (${order.weightKg} kg) diperbarui menjadi ${nextStatus}.`,
          order.pondId
        ),
      };
    });

    setToastMessage(
      isCompleting
        ? `Pesanan ${order.orderNumber} selesai — pendapatan & stok keluar dicatat.`
        : `Status ${order.orderNumber} diubah menjadi ${nextStatus}.`
    );
    return { success: true };
  };

  const addUserAccount = (input: AddUserInput) => {
    if (!currentUser || !canManageUsers(currentUser.role)) {
      return { success: false, error: 'Hanya Admin / Manager yang dapat menambah akun pegawai.' };
    }
    const emailTaken = state.users.some(
      (u) => u.email.toLowerCase() === input.email.trim().toLowerCase()
    );
    if (emailTaken) {
      return { success: false, error: 'Email sudah digunakan oleh akun lain.' };
    }

    const generatedUsername =
      input.email.split('@')[0]?.replace(/[^a-zA-Z0-9_]/g, '').toLowerCase() ||
      input.name.toLowerCase().replace(/\s+/g, '');

    const newUser: UserAccount = {
      id: `usr-peg-${Date.now()}`,
      username: generatedUsername,
      name: input.name.trim(),
      email: input.email.trim().toLowerCase(),
      password: input.password || '123456',
      role: 'PEGAWAI',
      jobTitle: input.jobTitle.trim() || 'Teknisi Kolam',
      phone: input.phone.trim(),
      assignedPondIds: input.assignedPondIds,
      active: true,
    };

    setState((prev) => ({
      ...prev,
      users: [...prev.users, newUser],
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Pengguna',
        'Menambahkan akun pegawai baru',
        `${newUser.name} (${newUser.email}) ditugaskan ke ${newUser.assignedPondIds.length} kolam.`
      ),
    }));
    setToastMessage(`Akun pegawai ${newUser.name} berhasil dibuat.`);
    return { success: true };
  };

  const toggleUserActive = (userId: string) => {
    if (!currentUser || !canManageUsers(currentUser.role)) {
      return { success: false, error: 'Hanya Admin / Manager yang dapat mengubah status akun.' };
    }
    if (userId === currentUser.id) {
      return { success: false, error: 'Anda tidak dapat menonaktifkan akun sendiri.' };
    }
    const target = state.users.find((u) => u.id === userId);
    if (!target) return { success: false, error: 'Pengguna tidak ditemukan.' };

    const nextActive = !target.active;
    setState((prev) => ({
      ...prev,
      users: prev.users.map((u) => (u.id === userId ? { ...u, active: nextActive } : u)),
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Pengguna',
        nextActive ? 'Mengaktifkan akun pegawai' : 'Menonaktifkan akun pegawai',
        `Akun ${target.name} kini berstatus ${nextActive ? 'Aktif' : 'Nonaktif'}.`
      ),
    }));
    setToastMessage(`Status ${target.name} diubah menjadi ${nextActive ? 'Aktif' : 'Nonaktif'}.`);
    return { success: true };
  };

  const updateUserAssignedPonds = (userId: string, pondIds: string[]) => {
    if (!currentUser || !canManageUsers(currentUser.role)) {
      return { success: false, error: 'Hanya Admin / Manager yang dapat mengatur penugasan kolam.' };
    }
    const target = state.users.find((u) => u.id === userId);
    if (!target) return { success: false, error: 'Pengguna tidak ditemukan.' };

    setState((prev) => ({
      ...prev,
      users: prev.users.map((u) => (u.id === userId ? { ...u, assignedPondIds: pondIds } : u)),
      activityLogs: appendActivity(
        prev,
        currentUser,
        'Pengguna',
        'Memperbarui penugasan kolam',
        `${target.name} kini bertanggung jawab atas ${pondIds.length} kolam.`
      ),
    }));
    setToastMessage(`Penugasan kolam untuk ${target.name} diperbarui.`);
    return { success: true };
  };

  const resetDemoData = () => {
    const fresh: PersistedState = {
      users: INITIAL_USERS,
      ponds: INITIAL_PONDS,
      periods: INITIAL_PERIODS,
      harvestRecords: INITIAL_HARVEST_RECORDS,
      periodRequests: INITIAL_PERIOD_REQUESTS,
      monitoringLogs: INITIAL_MONITORING_LOGS,
      stockBatches: INITIAL_STOCK_BATCHES,
      stockMovements: INITIAL_STOCK_MOVEMENTS,
      orders: INITIAL_ORDERS,
      revenueEntries: INITIAL_REVENUE_ENTRIES,
      activityLogs: INITIAL_ACTIVITY_LOGS,
      currentUserId: currentUser?.id ?? null,
    };
    setState(fresh);
    setSelectedPondId(null);
    setToastMessage('Data simulasi LeleQu telah dikembalikan ke kondisi awal.');
  };

  return (
    <LeleQuContext.Provider
      value={{
        currentUser,
        activeModule,
        selectedPondId,
        accessAlert,
        toastMessage,
        users: state.users,
        ponds: state.ponds,
        periods: state.periods,
        harvestRecords: state.harvestRecords,
        periodRequests: state.periodRequests,
        monitoringLogs: state.monitoringLogs,
        stockBatches: state.stockBatches,
        stockMovements: state.stockMovements,
        orders: state.orders,
        revenueEntries: state.revenueEntries,
        activityLogs: state.activityLogs,
        login,
        logout,
        navigate,
        setSelectedPondId,
        dismissAccessAlert: () => setAccessAlert(null),
        dismissToast: () => setToastMessage(null),
        addPond,
        updatePond,
        deletePond,
        updatePondOperationalStatus,
        addMonitoringLog,
        updateMonitoringLog,
        deleteMonitoringLog,
        recordHarvest,
        confirmHarvestRecord,
        submitPeriodRequest,
        reviewPeriodRequest,
        createDirectPeriod,
        confirmPeriodStocking,
        updateActivePeriodStatus,
        correctCompletedPeriod,
        recordStockIn,
        recordStockOut,
        createOrder,
        updateOrderStatus,
        addUserAccount,
        toggleUserActive,
        updateUserAssignedPonds,
        resetDemoData,
      }}
    >
      {children}
    </LeleQuContext.Provider>
  );
}

export function useLeleQu(): LeleQuContextValue {
  const ctx = useContext(LeleQuContext);
  if (!ctx) {
    throw new Error('useLeleQu must be used within a LeleQuProvider');
  }
  return ctx;
}
