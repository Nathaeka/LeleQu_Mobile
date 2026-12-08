export type UserRole = 'ADMIN' | 'PEGAWAI';

export type ModuleId =
  | 'dashboard'
  | 'monitoring'
  | 'ponds'
  | 'stock'
  | 'orders'
  | 'more'
  | 'profile'
  | 'revenue'
  | 'history'
  | 'users';

export interface UserAccount {
  id: string;
  username: string;
  name: string;
  email: string;
  password: string;
  role: UserRole;
  jobTitle: string;
  phone: string;
  assignedPondIds: string[];
  active: boolean;
  avatarUrl?: string;
}

export type PondStatus = 'Normal' | 'Perlu Perhatian' | 'Kritis';
export type PondType = 'Bioflok' | 'Beton' | 'Terpal';
export type FishStage = 'Siap Panen' | 'Pembesaran' | 'Karantina';
export type PondOperationalStatus = 'Aktif' | 'Pasca Panen' | 'Persiapan' | 'Nonaktif';
export type PeriodStatus =
  | 'Persiapan'
  | 'Menunggu Penebaran'
  | 'Pembesaran'
  | 'Siap Panen'
  | 'Panen'
  | 'Selesai';

export interface WaterQuality {
  ph: number;
  tempC: number;
  clarity: 'Jernih Hijau' | 'Keruh Ringan' | 'Keruh Pekat';
  cleanliness: 'Bersih' | 'Cukup Bersih' | 'Perlu Pengurasan';
  waterNotes: string;
}

export interface FishHealthStatus {
  activity: 'Aktif Merata' | 'Kurang Aktif' | 'Lemas / Mengambang';
  appetite: 'Sangat Baik' | 'Menurun' | 'Tidak Mau Makan';
  feedResponse: 'Responsif Cepat' | 'Lambat Merespons' | 'Tidak Merespons';
  physicalCondition: 'Sehat & Mulus' | 'Luka Ringan / Sirip Rusak' | 'Bercak / Jamur';
  symptoms: string;
  suspectedIssue: string;
  officerNote: string;
}

export interface HistoricalCorrection {
  id: string;
  reason: string;
  correctedBy: string;
  correctedAt: string;
  summary: string;
}

export interface CultivationPeriod {
  id: string;
  pondId: string;
  pondName: string;
  periodNumber: number;
  status: PeriodStatus;
  plannedStockingDate: string;
  startDate: string | null;
  endDate: string | null;
  seedSource: string;
  initialSeedCount: number;
  estimatedFishCount: number;
  estimatedWeightKg: number;
  avgWeightGrams: number;
  totalAddedFishCount: number;
  totalMortalityCount: number;
  totalHarvestedWeightKg: number;
  totalHarvestedFishCount: number;
  additionNotes: string;
  mortalityNotes: string;
  harvestNotes: string;
  healthStatus: PondStatus;
  createdBy: string;
  createdAt: string;
  closedBy?: string;
  closedAt?: string;
  historicalCorrections?: HistoricalCorrection[];
}

export type HarvestType = 'Panen Sebagian' | 'Panen Seluruhnya';
export type HarvestConfirmationStatus = 'Menunggu Konfirmasi' | 'Dikonfirmasi';

export interface HarvestRecord {
  id: string;
  pondId: string;
  pondName: string;
  periodId: string;
  periodNumber: number;
  harvestType: HarvestType;
  harvestDate: string;
  fishCount: number | null;
  weightKg: number;
  officerName: string;
  notes: string;
  confirmationStatus: HarvestConfirmationStatus;
  confirmedBy?: string;
  confirmedAt?: string;
  stockMovementId?: string | null;
}

export type PeriodRequestStatus = 'Menunggu Persetujuan' | 'Disetujui' | 'Ditolak';

export interface PeriodStartRequest {
  id: string;
  pondId: string;
  pondName: string;
  proposedPeriodNumber: number;
  seedCount: number;
  initialWeightKg: number;
  plannedStockingDate: string;
  seedSource: string;
  notes: string;
  requestedBy: string;
  requestedAt: string;
  status: PeriodRequestStatus;
  reviewedBy?: string;
  reviewedAt?: string;
  reviewNote?: string;
  createdPeriodId?: string;
}

export interface Pond {
  id: string;
  code: string;
  name: string;
  type: PondType;
  location: string;
  stockingDate: string;
  capacityKg: number;
  capacity: number;
  initialSeedCount: number;
  population: number;
  estimatedWeightKg: number;
  avgWeightGrams: number;
  additionNotes: string;
  mortalityNotes: string;
  harvestHistoryNote: string;
  fishStage: FishStage;
  status: PondStatus;
  operationalStatus: PondOperationalStatus;
  activePeriodId: string | null;
  waterQuality: WaterQuality;
  fishHealth: FishHealthStatus;
  fishHealthNote: string;
  lastCheckedAt: string;
  lastCheckedBy: string;
}

export interface MonitoringLog {
  id: string;
  pondId: string;
  pondName: string;
  periodId: string;
  periodNumber: number;
  recordedAt: string;
  recordedBy: string;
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
  notes: string;
  statusResult: PondStatus;
  correctionReason?: string;
  correctedBy?: string;
  correctedAt?: string;
}

export type StockCategory = 'Bibit' | 'Konsumsi' | 'Indukan';

export interface StockBatch {
  id: string;
  pondId: string;
  pondName: string;
  category: StockCategory;
  sizeGrade: string;
  quantityEkor: number;
  weightKg: number;
  updatedAt: string;
}

export type StockDirection = 'MASUK' | 'KELUAR';
export type StockReason =
  | 'Tebar Bibit'
  | 'Panen Masuk'
  | 'Panen Sebagian'
  | 'Panen Seluruhnya'
  | 'Penjualan'
  | 'Mortalitas'
  | 'Sortir Kolam';

export interface StockMovement {
  id: string;
  batchId: string;
  pondId: string;
  pondName: string;
  periodId?: string;
  harvestId?: string;
  direction: StockDirection;
  reason: StockReason;
  quantityEkor: number;
  weightKg: number;
  note: string;
  recordedBy: string;
  recordedAt: string;
}

export type OrderStatus =
  | 'Menunggu'
  | 'Diproses'
  | 'Siap Kirim'
  | 'Selesai'
  | 'Dibatalkan';

export interface CustomerOrder {
  id: string;
  orderNumber: string;
  customerName: string;
  customerPhone: string;
  customerAddress: string;
  pondId: string;
  pondName: string;
  sizeGrade: string;
  weightKg: number;
  pricePerKg: number;
  totalAmount: number;
  status: OrderStatus;
  orderDate: string;
  deliveryDate: string;
  paymentMethod: 'Transfer Bank' | 'Tunai' | 'QRIS';
  notes: string;
}

export interface RevenueEntry {
  id: string;
  date: string;
  orderNumber: string;
  customerName: string;
  weightKg: number;
  amount: number;
  paymentMethod: 'Transfer Bank' | 'Tunai' | 'QRIS';
  notes: string;
}

export interface MonthlyRevenueSummary {
  monthLabel: string;
  revenue: number;
  weightKg: number;
}

export type ActivityCategory =
  | 'Monitoring'
  | 'Panen'
  | 'Periode'
  | 'Stok'
  | 'Pesanan'
  | 'Kolam'
  | 'Pengguna';

export interface ActivityLog {
  id: string;
  timestamp: string;
  actorName: string;
  actorRole: UserRole;
  category: ActivityCategory;
  action: string;
  detail: string;
  pondId?: string;
  periodId?: string;
}
