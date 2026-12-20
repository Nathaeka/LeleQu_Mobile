import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  NotFoundException,
} from '@nestjs/common';
import {
  HarvestConfirmationStatus,
  HarvestType,
  PeriodStatus,
  PondHealthStatus,
  PondOperationalStatus,
  StockMutationType,
  UserRole,
} from '@prisma/client';
import { HarvestRequestDecision } from './dto/process-harvest-request.dto';
import { HarvestService } from './harvest.service';

describe('HarvestService', () => {
  const employeeUser = {
    userId: 'emp-1',
    username: 'tomo',
    role: UserRole.EMPLOYEE,
  };
  const managerUser = {
    userId: 'mgr-1',
    username: 'manager',
    role: UserRole.MANAGER,
  };

  const mockPond = {
    id: 'pond-a1',
    code: 'KLM-A1',
    name: 'Kolam A1',
    operationalStatus: PondOperationalStatus.AKTIF,
    healthStatus: PondHealthStatus.NORMAL,
  };

  const mockPeriod = {
    id: 'period-1',
    pondId: 'pond-a1',
    periodNumber: 1,
    status: PeriodStatus.PEMBESARAN,
    startDate: new Date('2026-10-01'),
    endDate: null,
    initialSeedCount: 2500,
    estimatedFishCount: 2400,
    estimatedWeightKg: 300,
    totalHarvestedWeightKg: 20,
  };

  let prismaMock: any;
  let notificationsMock: any;
  let service: HarvestService;

  beforeEach(() => {
    prismaMock = {
      pond: {
        findUnique: jest.fn(),
        update: jest.fn(),
      },
      pondAssignment: {
        findUnique: jest.fn(),
        findMany: jest.fn(),
      },
      cultivationPeriod: {
        findUnique: jest.fn(),
        findFirst: jest.fn(),
        update: jest.fn(),
      },
      harvest: {
        create: jest.fn(),
        findFirst: jest.fn(),
        findMany: jest.fn(),
        findUnique: jest.fn(),
        findUniqueOrThrow: jest.fn(),
        count: jest.fn(),
        update: jest.fn(),
      },
      stockMutation: {
        create: jest.fn(),
      },
      $transaction: jest.fn((cb: (tx: any) => Promise<any>) => cb(prismaMock)),
    };

    notificationsMock = {
      notifyManagersHarvestRequest: jest.fn().mockResolvedValue([]),
      notifyEmployeeHarvestDecision: jest.fn().mockResolvedValue({}),
    };

    service = new HarvestService(prismaMock, notificationsMock);
  });

  describe('createPartialHarvest', () => {
    it('mencatat panen sebagian, memperbarui estimasi periode tanpa menutupnya, dan mencatat mutasi stok', async () => {
      prismaMock.pond.findUnique.mockResolvedValue(mockPond);
      prismaMock.pondAssignment.findUnique.mockResolvedValue({
        userId: 'emp-1',
        pondId: 'pond-a1',
      });
      prismaMock.cultivationPeriod.findFirst.mockResolvedValue(mockPeriod);

      const createdHarvest = {
        id: 'harv-1',
        pondId: 'pond-a1',
        periodId: 'period-1',
        officerId: 'emp-1',
        harvestType: HarvestType.PARTIAL,
        weightKg: 40,
        fishCount: 300,
        confirmationStatus: HarvestConfirmationStatus.CONFIRMED,
        pond: mockPond,
        period: {
          ...mockPeriod,
          estimatedWeightKg: 260,
          estimatedFishCount: 2100,
          totalHarvestedWeightKg: 60,
        },
        officer: { id: 'emp-1', username: 'tomo', fullName: 'Tomo', role: UserRole.EMPLOYEE },
        confirmedBy: { id: 'emp-1', username: 'tomo', fullName: 'Tomo', role: UserRole.EMPLOYEE },
      };

      prismaMock.harvest.create.mockResolvedValue(createdHarvest);
      prismaMock.harvest.findUniqueOrThrow.mockResolvedValue(createdHarvest);

      const result = await service.createPartialHarvest(employeeUser, {
        pondId: 'pond-a1',
        weightKg: 40,
        fishCount: 300,
        notes: 'Panen sebagian pagi',
      });

      expect(result.data.harvestType).toBe(HarvestType.PARTIAL);
      expect(result.data.confirmationStatus).toBe(HarvestConfirmationStatus.CONFIRMED);
      expect(result.data.confirmationStatusLabel).toBe('Disetujui');
      expect(prismaMock.cultivationPeriod.update).toHaveBeenCalledWith({
        where: { id: 'period-1' },
        data: {
          totalHarvestedWeightKg: 60,
          estimatedWeightKg: 260,
          estimatedFishCount: 2100,
        },
      });
      expect(prismaMock.stockMutation.create).toHaveBeenCalledWith(
        expect.objectContaining({
          data: expect.objectContaining({
            type: StockMutationType.IN,
            weightKg: 40,
            createdById: 'emp-1',
          }),
        }),
      );
    });

    it('menolak jika pegawai tidak ditugaskan pada kolam tersebut (403)', async () => {
      prismaMock.pond.findUnique.mockResolvedValue(mockPond);
      prismaMock.pondAssignment.findUnique.mockResolvedValue(null);

      await expect(
        service.createPartialHarvest(employeeUser, {
          pondId: 'pond-a1',
          weightKg: 20,
        }),
      ).rejects.toThrow(ForbiddenException);
    });

    it('menolak jika kolam tidak ditemukan (404)', async () => {
      prismaMock.pond.findUnique.mockResolvedValue(null);

      await expect(
        service.createPartialHarvest(employeeUser, {
          pondId: 'pond-unknown',
          weightKg: 20,
        }),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('createFullHarvestRequest', () => {
    it('membuat pengajuan panen seluruhnya berstatus PENDING_CONFIRMATION tanpa menutup periode', async () => {
      prismaMock.pond.findUnique.mockResolvedValue(mockPond);
      prismaMock.pondAssignment.findUnique.mockResolvedValue({
        userId: 'emp-1',
        pondId: 'pond-a1',
      });
      prismaMock.cultivationPeriod.findFirst.mockResolvedValue(mockPeriod);
      prismaMock.harvest.findFirst.mockResolvedValue(null);

      const pendingHarvest = {
        id: 'req-1',
        pondId: 'pond-a1',
        periodId: 'period-1',
        officerId: 'emp-1',
        harvestType: HarvestType.FULL,
        weightKg: 260,
        fishCount: 2100,
        confirmationStatus: HarvestConfirmationStatus.PENDING_CONFIRMATION,
        pond: mockPond,
        period: mockPeriod,
        officer: { id: 'emp-1', username: 'tomo', fullName: 'Tomo', role: UserRole.EMPLOYEE },
        confirmedBy: null,
      };
      prismaMock.harvest.create.mockResolvedValue(pendingHarvest);

      const res = await service.createFullHarvestRequest(employeeUser, {
        pondId: 'pond-a1',
        weightKg: 260,
        fishCount: 2100,
        notes: 'Siap panen total',
      });

      expect(res.periodClosed).toBe(false);
      expect(res.data.confirmationStatus).toBe(HarvestConfirmationStatus.PENDING_CONFIRMATION);
      expect(res.data.confirmationStatusLabel).toBe('Menunggu');
      expect(prismaMock.cultivationPeriod.update).not.toHaveBeenCalled();
      expect(notificationsMock.notifyManagersHarvestRequest).toHaveBeenCalledWith(
        expect.objectContaining({
          pondName: 'Kolam A1',
          weightKg: 260,
          harvestId: 'req-1',
        }),
      );
    });

    it('menolak duplikasi pengajuan panen seluruhnya yang masih menunggu (409)', async () => {
      prismaMock.pond.findUnique.mockResolvedValue(mockPond);
      prismaMock.pondAssignment.findUnique.mockResolvedValue({
        userId: 'emp-1',
        pondId: 'pond-a1',
      });
      prismaMock.cultivationPeriod.findFirst.mockResolvedValue(mockPeriod);
      prismaMock.harvest.findFirst.mockResolvedValue({ id: 'existing-req' });

      await expect(
        service.createFullHarvestRequest(employeeUser, {
          pondId: 'pond-a1',
          weightKg: 200,
        }),
      ).rejects.toThrow(ConflictException);
    });
  });

  describe('processHarvestRequest', () => {
    const pendingRequest = {
      id: 'req-1',
      pondId: 'pond-a1',
      periodId: 'period-1',
      officerId: 'emp-1',
      harvestType: HarvestType.FULL,
      weightKg: 260,
      fishCount: 2100,
      confirmationStatus: HarvestConfirmationStatus.PENDING_CONFIRMATION,
      pond: mockPond,
      period: mockPeriod,
      officer: { id: 'emp-1', username: 'tomo', fullName: 'Tomo', role: UserRole.EMPLOYEE },
    };

    it('menyetujui pengajuan panen seluruhnya dan menutup periode budidaya', async () => {
      prismaMock.harvest.findUnique.mockResolvedValue(pendingRequest);
      prismaMock.harvest.findUniqueOrThrow.mockResolvedValue({
        ...pendingRequest,
        confirmationStatus: HarvestConfirmationStatus.CONFIRMED,
        confirmedById: 'mgr-1',
      });

      const result = await service.processHarvestRequest(managerUser, 'req-1', {
        action: HarvestRequestDecision.APPROVE,
      });

      expect(result.periodClosed).toBe(true);
      expect(result.data.confirmationStatus).toBe(HarvestConfirmationStatus.CONFIRMED);
      expect(prismaMock.cultivationPeriod.update).toHaveBeenCalledWith(
        expect.objectContaining({
          where: { id: 'period-1' },
          data: expect.objectContaining({
            status: PeriodStatus.SELESAI,
            estimatedWeightKg: 0,
            estimatedFishCount: 0,
          }),
        }),
      );
      expect(prismaMock.pond.update).toHaveBeenCalledWith({
        where: { id: 'pond-a1' },
        data: { operationalStatus: PondOperationalStatus.PASCA_PANEN },
      });
      expect(notificationsMock.notifyEmployeeHarvestDecision).toHaveBeenCalledWith(
        expect.objectContaining({ employeeId: 'emp-1', approved: true }),
      );
    });

    it('menolak pengajuan panen seluruhnya sambil menjaga periode tetap aktif', async () => {
      prismaMock.harvest.findUnique.mockResolvedValue(pendingRequest);
      prismaMock.harvest.update.mockResolvedValue({
        ...pendingRequest,
        confirmationStatus: HarvestConfirmationStatus.REJECTED,
        rejectionReason: 'Belum cukup umur panen',
      });

      const result = await service.processHarvestRequest(managerUser, 'req-1', {
        action: HarvestRequestDecision.REJECT,
        rejectionReason: 'Belum cukup umur panen',
      });

      expect(result.periodClosed).toBe(false);
      expect(result.data.confirmationStatus).toBe(HarvestConfirmationStatus.REJECTED);
      expect(prismaMock.cultivationPeriod.update).not.toHaveBeenCalled();
      expect(notificationsMock.notifyEmployeeHarvestDecision).toHaveBeenCalledWith(
        expect.objectContaining({ employeeId: 'emp-1', approved: false }),
      );
    });

    it('menolak pemrosesan ulang pengajuan yang sudah diproses (400)', async () => {
      prismaMock.harvest.findUnique.mockResolvedValue({
        ...pendingRequest,
        confirmationStatus: HarvestConfirmationStatus.CONFIRMED,
      });

      await expect(
        service.processHarvestRequest(managerUser, 'req-1', {
          action: HarvestRequestDecision.APPROVE,
        }),
      ).rejects.toThrow(BadRequestException);
    });
  });
});
