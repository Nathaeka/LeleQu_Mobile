import { NotFoundException } from '@nestjs/common';
import {
  HarvestConfirmationStatus,
  HarvestType,
  NotificationType,
  OrderStatus,
  PondHealthStatus,
  PondOperationalStatus,
  UserRole,
} from '@prisma/client';
import { EmployeeDashboardService } from './employee-dashboard.service';

describe('EmployeeDashboardService', () => {
  const employeeUser = {
    userId: 'emp-1',
    username: 'tomo',
    role: UserRole.EMPLOYEE,
  };

  let prismaMock: any;
  let notificationsMock: any;
  let service: EmployeeDashboardService;

  beforeEach(() => {
    prismaMock = {
      user: {
        findUnique: jest.fn(),
      },
      pondAssignment: {
        findMany: jest.fn(),
      },
      pond: {
        findMany: jest.fn(),
      },
      harvest: {
        aggregate: jest.fn(),
        count: jest.fn(),
        findMany: jest.fn(),
      },
      order: {
        count: jest.fn(),
      },
      orderStatusHistory: {
        findMany: jest.fn(),
      },
      monitoringLog: {
        findMany: jest.fn(),
      },
    };

    notificationsMock = {
      findLatestForUser: jest.fn().mockResolvedValue({
        unreadCount: 2,
        hasNewOrderBanner: true,
        newOrderBanner: {
          id: 'notif-1',
          type: NotificationType.NEW_ORDER,
          orderNumber: 'ORD-2612-01',
          title: 'Pesanan Baru Masuk',
          isRead: false,
        },
        unreadNewOrders: [],
        notifications: [],
      }),
    };

    service = new EmployeeDashboardService(prismaMock, notificationsMock);
  });

  it('mengembalikan ringkasan dashboard dinamis pegawai dari database', async () => {
    prismaMock.user.findUnique.mockResolvedValue({
      id: 'emp-1',
      username: 'tomo',
      fullName: 'Tomo Wijaya',
      jobTitle: 'Operator Budidaya',
      role: UserRole.EMPLOYEE,
      isActive: true,
    });
    prismaMock.pondAssignment.findMany.mockResolvedValue([
      { pondId: 'pond-1' },
      { pondId: 'pond-2' },
    ]);
    prismaMock.harvest.aggregate.mockResolvedValue({
      _sum: { weightKg: 125.5, fishCount: 980 },
    });
    prismaMock.harvest.count
      .mockResolvedValueOnce(4) // totalHarvestCount
      .mockResolvedValueOnce(1); // pendingHarvestRequestCount
    prismaMock.order.count
      .mockResolvedValueOnce(2) // MENUNGGU
      .mockResolvedValueOnce(1) // DIPROSES
      .mockResolvedValueOnce(5); // SELESAI
    prismaMock.pond.findMany.mockResolvedValue([
      {
        id: 'pond-1',
        code: 'KLM-A1',
        name: 'Kolam A1',
        type: 'Terpal',
        location: 'Blok A',
        maxCapacityKg: 350,
        operationalStatus: PondOperationalStatus.AKTIF,
        healthStatus: PondHealthStatus.NORMAL,
        periods: [{ id: 'p-1', estimatedFishCount: 2400 }],
        monitoringLogs: [],
      },
      {
        id: 'pond-2',
        code: 'KLM-A2',
        name: 'Kolam A2',
        type: 'Terpal',
        location: 'Blok A',
        maxCapacityKg: 350,
        operationalStatus: PondOperationalStatus.AKTIF,
        healthStatus: PondHealthStatus.ATTENTION,
        periods: [{ id: 'p-2', estimatedFishCount: 2200 }],
        monitoringLogs: [],
      },
    ]);
    prismaMock.harvest.findMany.mockResolvedValue([
      {
        id: 'h-1',
        harvestType: HarvestType.PARTIAL,
        weightKg: 30,
        fishCount: 240,
        confirmationStatus: HarvestConfirmationStatus.CONFIRMED,
        createdAt: new Date('2026-12-20T09:00:00Z'),
        pond: { id: 'pond-1', code: 'KLM-A1', name: 'Kolam A1' },
        officer: { id: 'emp-1', fullName: 'Tomo Wijaya' },
      },
    ]);
    prismaMock.orderStatusHistory.findMany.mockResolvedValue([
      {
        id: 'oh-1',
        previousStatus: OrderStatus.MENUNGGU,
        newStatus: OrderStatus.DIPROSES,
        note: 'Diproses',
        changedAt: new Date('2026-12-20T10:00:00Z'),
        order: { id: 'ord-1', orderNumber: 'ORD-01', customerName: 'Pak Budi', weightKg: 20 },
        changedBy: { id: 'emp-1', fullName: 'Tomo Wijaya' },
      },
    ]);
    prismaMock.monitoringLog.findMany.mockResolvedValue([]);

    const dashboard = await service.getDashboard(employeeUser);

    expect(dashboard.summary).toEqual({
      totalHarvestWeightKg: 125.5,
      totalHarvestFishCount: 980,
      totalHarvestCount: 4,
      pendingHarvestRequestCount: 1,
      incomingOrdersCount: 2,
      processingOrdersCount: 1,
      completedOrdersCount: 5,
      assignedPondsCount: 2,
      normalPondsCount: 1,
      attentionPondsCount: 1,
      unreadNotificationsCount: 2,
    });
    expect(dashboard.hasNewOrderBanner).toBe(true);
    expect(dashboard.assignedPonds).toHaveLength(2);
    expect(dashboard.recentActivities[0].type).toBe('ORDER_STATUS');
    expect(dashboard.recentActivities[1].type).toBe('HARVEST');
  });

  it('melempar 404 jika akun pegawai tidak ditemukan', async () => {
    prismaMock.user.findUnique.mockResolvedValue(null);

    await expect(service.getDashboard(employeeUser)).rejects.toThrow(
      NotFoundException,
    );
  });
});
