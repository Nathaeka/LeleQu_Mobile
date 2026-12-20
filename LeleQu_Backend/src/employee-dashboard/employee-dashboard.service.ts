import { Injectable, NotFoundException } from '@nestjs/common';
import {
  HarvestConfirmationStatus,
  HarvestType,
  OrderStatus,
  PeriodStatus,
  PondHealthStatus,
  Prisma,
  UserRole,
} from '@prisma/client';
import { AuthUserPayload } from '../common/decorators/current-user.decorator';
import { NotificationsService } from '../notifications/notifications.service';
import { PrismaService } from '../prisma/prisma.service';

export interface DashboardActivityItem {
  id: string;
  type: 'HARVEST' | 'HARVEST_REQUEST' | 'ORDER_STATUS' | 'MONITORING';
  title: string;
  description: string;
  status: string;
  timestamp: Date;
  metadata: Record<string, unknown>;
}

@Injectable()
export class EmployeeDashboardService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
  ) {}

  private async getAssignedPondIds(user: AuthUserPayload): Promise<string[]> {
    if (user.role !== UserRole.EMPLOYEE) {
      const ponds = await this.prisma.pond.findMany({ select: { id: true } });
      return ponds.map((p) => p.id);
    }

    const assignments = await this.prisma.pondAssignment.findMany({
      where: { userId: user.userId },
      select: { pondId: true },
    });
    return assignments.map((a) => a.pondId);
  }

  private buildHarvestWhere(
    user: AuthUserPayload,
    assignedPondIds: string[],
  ): Prisma.HarvestWhereInput {
    if (user.role !== UserRole.EMPLOYEE) {
      return {};
    }

    return {
      OR: [
        { officerId: user.userId },
        ...(assignedPondIds.length > 0
          ? [{ pondId: { in: assignedPondIds } }]
          : []),
      ],
    };
  }

  private buildOrderWhere(user: AuthUserPayload): Prisma.OrderWhereInput {
    if (user.role !== UserRole.EMPLOYEE) {
      return {};
    }

    return {
      OR: [
        { assignedEmployeeId: user.userId },
        { assignedEmployeeId: null },
      ],
    };
  }

  async getDashboard(user: AuthUserPayload) {
    const employee = await this.prisma.user.findUnique({
      where: { id: user.userId },
      select: {
        id: true,
        username: true,
        fullName: true,
        jobTitle: true,
        phone: true,
        email: true,
        role: true,
        isActive: true,
      },
    });

    if (!employee) {
      throw new NotFoundException('Akun pegawai tidak ditemukan.');
    }

    const assignedPondIds = await this.getAssignedPondIds(user);
    const harvestScopeWhere = this.buildHarvestWhere(user, assignedPondIds);
    const orderScopeWhere = this.buildOrderWhere(user);

    const [
      harvestAggregate,
      totalHarvestCount,
      pendingHarvestRequestCount,
      incomingOrdersCount,
      processingOrdersCount,
      completedOrdersCount,
      assignedPonds,
      latestNotificationsPayload,
      recentActivities,
    ] = await Promise.all([
      this.prisma.harvest.aggregate({
        where: {
          ...harvestScopeWhere,
          confirmationStatus: HarvestConfirmationStatus.CONFIRMED,
        },
        _sum: {
          weightKg: true,
          fishCount: true,
        },
      }),
      this.prisma.harvest.count({
        where: harvestScopeWhere,
      }),
      this.prisma.harvest.count({
        where: {
          ...harvestScopeWhere,
          harvestType: HarvestType.FULL,
          confirmationStatus: HarvestConfirmationStatus.PENDING_CONFIRMATION,
        },
      }),
      this.prisma.order.count({
        where: {
          ...orderScopeWhere,
          status: OrderStatus.MENUNGGU,
        },
      }),
      this.prisma.order.count({
        where: {
          ...orderScopeWhere,
          status: OrderStatus.DIPROSES,
        },
      }),
      this.prisma.order.count({
        where: {
          ...orderScopeWhere,
          status: OrderStatus.SELESAI,
        },
      }),
      this.prisma.pond.findMany({
        where: { id: { in: assignedPondIds } },
        orderBy: { code: 'asc' },
        include: {
          periods: {
            where: { status: { not: PeriodStatus.SELESAI } },
            orderBy: { periodNumber: 'desc' },
            take: 1,
          },
          monitoringLogs: {
            orderBy: { recordedAt: 'desc' },
            take: 1,
            select: {
              id: true,
              waterCondition: true,
              waterPh: true,
              waterTempC: true,
              mortalityCount: true,
              feedAmountKg: true,
              resultStatus: true,
              recordedAt: true,
            },
          },
        },
      }),
      this.notificationsService.findLatestForUser(user.userId, 5),
      this.getRecentActivities(user, 10),
    ]);

    const normalPondsCount = assignedPonds.filter(
      (p) => p.healthStatus === PondHealthStatus.NORMAL,
    ).length;
    const attentionPondsCount = assignedPonds.filter(
      (p) => p.healthStatus === PondHealthStatus.ATTENTION,
    ).length;

    return {
      employee,
      summary: {
        totalHarvestWeightKg: Number(
          (harvestAggregate._sum.weightKg ?? 0).toFixed(2),
        ),
        totalHarvestFishCount: harvestAggregate._sum.fishCount ?? 0,
        totalHarvestCount,
        pendingHarvestRequestCount,
        incomingOrdersCount,
        processingOrdersCount,
        completedOrdersCount,
        assignedPondsCount: assignedPonds.length,
        normalPondsCount,
        attentionPondsCount,
        unreadNotificationsCount: latestNotificationsPayload.unreadCount,
      },
      assignedPonds: assignedPonds.map((pond) => ({
        id: pond.id,
        code: pond.code,
        name: pond.name,
        type: pond.type,
        location: pond.location,
        maxCapacityKg: pond.maxCapacityKg,
        operationalStatus: pond.operationalStatus,
        healthStatus: pond.healthStatus,
        activePeriod: pond.periods[0] ?? null,
        latestMonitoring: pond.monitoringLogs[0] ?? null,
      })),
      hasNewOrderBanner: latestNotificationsPayload.hasNewOrderBanner,
      newOrderBanner: latestNotificationsPayload.newOrderBanner,
      latestNotifications: latestNotificationsPayload.notifications,
      recentActivities: recentActivities.data,
    };
  }

  async getRecentActivities(user: AuthUserPayload, limit = 15) {
    const safeLimit = Math.min(Math.max(limit, 1), 50);
    const assignedPondIds = await this.getAssignedPondIds(user);
    const harvestScopeWhere = this.buildHarvestWhere(user, assignedPondIds);

    const [recentHarvests, recentOrderChanges, recentMonitoring] =
      await Promise.all([
        this.prisma.harvest.findMany({
          where: harvestScopeWhere,
          orderBy: { createdAt: 'desc' },
          take: safeLimit,
          include: {
            pond: { select: { id: true, code: true, name: true } },
            officer: { select: { id: true, fullName: true } },
          },
        }),
        this.prisma.orderStatusHistory.findMany({
          where:
            user.role === UserRole.EMPLOYEE
              ? {
                  OR: [
                    { changedById: user.userId },
                    { order: { assignedEmployeeId: user.userId } },
                    { order: { assignedEmployeeId: null } },
                  ],
                }
              : {},
          orderBy: { changedAt: 'desc' },
          take: safeLimit,
          include: {
            order: {
              select: {
                id: true,
                orderNumber: true,
                customerName: true,
                weightKg: true,
              },
            },
            changedBy: {
              select: { id: true, fullName: true },
            },
          },
        }),
        this.prisma.monitoringLog.findMany({
          where:
            user.role === UserRole.EMPLOYEE
              ? {
                  OR: [
                    { officerId: user.userId },
                    ...(assignedPondIds.length > 0
                      ? [{ pondId: { in: assignedPondIds } }]
                      : []),
                  ],
                }
              : {},
          orderBy: { recordedAt: 'desc' },
          take: safeLimit,
          include: {
            pond: { select: { id: true, code: true, name: true } },
            officer: { select: { id: true, fullName: true } },
          },
        }),
      ]);

    const activities: DashboardActivityItem[] = [
      ...recentHarvests.map((h) => ({
        id: `harvest-${h.id}`,
        type: (h.harvestType === HarvestType.FULL
          ? 'HARVEST_REQUEST'
          : 'HARVEST') as DashboardActivityItem['type'],
        title:
          h.harvestType === HarvestType.FULL
            ? `Pengajuan Panen Seluruhnya - ${h.pond.name}`
            : `Panen Sebagian - ${h.pond.name}`,
        description: `${h.weightKg} kg (${h.fishCount} ekor) oleh ${h.officer.fullName}`,
        status: h.confirmationStatus,
        timestamp: h.createdAt,
        metadata: {
          harvestId: h.id,
          pondId: h.pond.id,
          pondCode: h.pond.code,
          weightKg: h.weightKg,
          harvestType: h.harvestType,
        },
      })),
      ...recentOrderChanges.map((history) => ({
        id: `order-history-${history.id}`,
        type: 'ORDER_STATUS' as const,
        title: `Pesanan ${history.order.orderNumber} (${history.newStatus})`,
        description:
          history.note ??
          `Pesanan ${history.order.customerName} (${history.order.weightKg} kg) diubah menjadi ${history.newStatus} oleh ${history.changedBy.fullName}`,
        status: history.newStatus,
        timestamp: history.changedAt,
        metadata: {
          orderId: history.order.id,
          orderNumber: history.order.orderNumber,
          previousStatus: history.previousStatus,
          newStatus: history.newStatus,
          changedBy: history.changedBy.fullName,
        },
      })),
      ...recentMonitoring.map((m) => ({
        id: `monitoring-${m.id}`,
        type: 'MONITORING' as const,
        title: `Monitoring ${m.pond.name}`,
        description: `Air ${m.waterCondition}, pH ${m.waterPh}, suhu ${m.waterTempC}°C, pakan ${m.feedAmountKg} kg`,
        status: m.resultStatus,
        timestamp: m.recordedAt,
        metadata: {
          monitoringId: m.id,
          pondId: m.pond.id,
          pondCode: m.pond.code,
          mortalityCount: m.mortalityCount,
          officerName: m.officer.fullName,
        },
      })),
    ];

    activities.sort(
      (a, b) =>
        new Date(b.timestamp).getTime() - new Date(a.timestamp).getTime(),
    );

    const sliced = activities.slice(0, safeLimit);

    return {
      data: sliced,
      meta: {
        total: sliced.length,
        limit: safeLimit,
      },
    };
  }
}
