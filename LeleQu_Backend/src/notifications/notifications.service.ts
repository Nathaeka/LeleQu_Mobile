import {
  ForbiddenException,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import { NotificationType, UserRole } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { QueryNotificationsDto } from './dto/query-notifications.dto';
import { NotificationsGateway } from './notifications.gateway';

export interface NotifyNewOrderInput {
  orderId: string;
  orderNumber: string;
  customerName: string;
  weightKg: number;
  totalAmount: number;
  assignedEmployeeId?: string | null;
}

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly gateway: NotificationsGateway,
  ) {}

  async findAllForUser(userId: string, query: QueryNotificationsDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const skip = (page - 1) * limit;

    const where = {
      userId,
      ...(query.isRead !== undefined ? { isRead: query.isRead } : {}),
      ...(query.type ? { type: query.type } : {}),
    };

    const [items, total, unreadCount] = await Promise.all([
      this.prisma.notification.findMany({
        where,
        orderBy: { createdAt: 'desc' },
        skip,
        take: limit,
        include: {
          order: {
            select: {
              id: true,
              orderNumber: true,
              customerName: true,
              status: true,
              weightKg: true,
              totalAmount: true,
            },
          },
        },
      }),
      this.prisma.notification.count({ where }),
      this.prisma.notification.count({ where: { userId, isRead: false } }),
    ]);

    return {
      data: items,
      meta: {
        total,
        unreadCount,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async findLatestForUser(userId: string, limit = 5) {
    const safeLimit = Math.min(Math.max(limit, 1), 20);
    const [latest, unreadNewOrders, unreadCount] = await Promise.all([
      this.prisma.notification.findMany({
        where: { userId },
        orderBy: { createdAt: 'desc' },
        take: safeLimit,
      }),
      this.prisma.notification.findMany({
        where: {
          userId,
          type: NotificationType.NEW_ORDER,
          isRead: false,
        },
        orderBy: { createdAt: 'desc' },
        take: 5,
      }),
      this.prisma.notification.count({
        where: { userId, isRead: false },
      }),
    ]);

    return {
      unreadCount,
      hasNewOrderBanner: unreadNewOrders.length > 0,
      newOrderBanner: unreadNewOrders[0] ?? null,
      unreadNewOrders,
      notifications: latest,
    };
  }

  async getUnreadCount(userId: string) {
    const [unreadCount, unreadNewOrderCount] = await Promise.all([
      this.prisma.notification.count({
        where: { userId, isRead: false },
      }),
      this.prisma.notification.count({
        where: {
          userId,
          type: NotificationType.NEW_ORDER,
          isRead: false,
        },
      }),
    ]);

    return {
      unreadCount,
      unreadNewOrderCount,
    };
  }

  async findOneForUser(userId: string, id: string) {
    const notification = await this.prisma.notification.findUnique({
      where: { id },
      include: {
        order: {
          select: {
            id: true,
            orderNumber: true,
            customerName: true,
            customerPhone: true,
            weightKg: true,
            totalAmount: true,
            status: true,
          },
        },
      },
    });

    if (!notification) {
      throw new NotFoundException('Notifikasi tidak ditemukan.');
    }

    if (notification.userId !== userId) {
      throw new ForbiddenException(
        'Anda tidak berhak mengakses notifikasi ini.',
      );
    }

    return notification;
  }

  async markAsRead(userId: string, id: string) {
    const notification = await this.findOneForUser(userId, id);

    if (notification.isRead) {
      return notification;
    }

    return this.prisma.notification.update({
      where: { id },
      data: {
        isRead: true,
        readAt: new Date(),
      },
    });
  }

  async markAllAsRead(userId: string) {
    const result = await this.prisma.notification.updateMany({
      where: { userId, isRead: false },
      data: {
        isRead: true,
        readAt: new Date(),
      },
    });

    return {
      message: 'Seluruh notifikasi telah ditandai sebagai sudah dibaca.',
      updatedCount: result.count,
    };
  }

  async notifyNewOrder(input: NotifyNewOrderInput) {
    let targetUserIds: string[] = [];

    if (input.assignedEmployeeId) {
      targetUserIds = [input.assignedEmployeeId];
    } else {
      const activeEmployees = await this.prisma.user.findMany({
        where: {
          role: UserRole.EMPLOYEE,
          isActive: true,
        },
        select: { id: true },
      });
      targetUserIds = activeEmployees.map((u) => u.id);
    }

    if (targetUserIds.length === 0) {
      this.logger.warn(
        `Tidak ada pegawai aktif untuk menerima notifikasi pesanan ${input.orderNumber}.`,
      );
      return [];
    }

    const title = 'Pesanan Baru Masuk';
    const message = `Pesanan ${input.orderNumber} dari ${input.customerName} (${input.weightKg} kg) menunggu untuk diproses.`;

    const createdNotifications = await Promise.all(
      targetUserIds.map((targetId) =>
        this.prisma.notification.create({
          data: {
            userId: targetId,
            type: NotificationType.NEW_ORDER,
            title,
            message,
            orderId: input.orderId,
            orderNumber: input.orderNumber,
            isRead: false,
          },
        }),
      ),
    );

    for (const notif of createdNotifications) {
      if (notif.userId) {
        this.gateway.emitNewOrderNotification(notif.userId, {
          notificationId: notif.id,
          orderId: input.orderId,
          orderNumber: input.orderNumber,
          title: notif.title,
          message: notif.message,
          customerName: input.customerName,
          weightKg: input.weightKg,
          totalAmount: input.totalAmount,
          isRead: notif.isRead,
          createdAt: notif.createdAt,
        });
      }
    }

    this.logger.log(
      `Notifikasi pesanan baru ${input.orderNumber} dikirim ke ${createdNotifications.length} pegawai.`,
    );

    return createdNotifications;
  }

  async notifyManagersHarvestRequest(params: {
    pondName: string;
    officerName: string;
    weightKg: number;
    harvestId: string;
  }) {
    const managers = await this.prisma.user.findMany({
      where: {
        role: { in: [UserRole.ADMIN, UserRole.MANAGER] },
        isActive: true,
      },
      select: { id: true },
    });

    if (managers.length === 0) return [];

    const created = await Promise.all(
      managers.map((m) =>
        this.prisma.notification.create({
          data: {
            userId: m.id,
            type: NotificationType.HARVEST_REQUEST,
            title: 'Pengajuan Panen Seluruhnya',
            message: `${params.officerName} mengajukan panen seluruhnya untuk ${params.pondName} (estimasi ${params.weightKg} kg).`,
            isRead: false,
          },
        }),
      ),
    );

    for (const notif of created) {
      if (notif.userId) {
        this.gateway.emitUserNotification(notif.userId, 'harvest_request', {
          notificationId: notif.id,
          harvestId: params.harvestId,
          title: notif.title,
          message: notif.message,
          createdAt: notif.createdAt,
        });
      }
    }

    return created;
  }

  async notifyEmployeeHarvestDecision(params: {
    employeeId: string;
    pondName: string;
    approved: boolean;
    reason?: string | null;
    harvestId: string;
  }) {
    const notif = await this.prisma.notification.create({
      data: {
        userId: params.employeeId,
        type: params.approved
          ? NotificationType.HARVEST_APPROVED
          : NotificationType.HARVEST_REJECTED,
        title: params.approved
          ? 'Pengajuan Panen Disetujui'
          : 'Pengajuan Panen Ditolak',
        message: params.approved
          ? `Pengajuan panen seluruhnya untuk ${params.pondName} telah disetujui dan periode budidaya resmi ditutup.`
          : `Pengajuan panen seluruhnya untuk ${params.pondName} ditolak.${params.reason ? ` Alasan: ${params.reason}` : ''}`,
        isRead: false,
      },
    });

    this.gateway.emitUserNotification(
      params.employeeId,
      'harvest_request_updated',
      {
        notificationId: notif.id,
        harvestId: params.harvestId,
        approved: params.approved,
        title: notif.title,
        message: notif.message,
        createdAt: notif.createdAt,
      },
    );

    return notif;
  }
}
