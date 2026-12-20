import { ForbiddenException, NotFoundException } from '@nestjs/common';
import { NotificationType, UserRole } from '@prisma/client';
import { NotificationsService } from './notifications.service';

describe('NotificationsService', () => {
  let prismaMock: any;
  let gatewayMock: any;
  let service: NotificationsService;

  beforeEach(() => {
    prismaMock = {
      user: {
        findMany: jest.fn(),
      },
      notification: {
        create: jest.fn(),
        findMany: jest.fn(),
        findUnique: jest.fn(),
        count: jest.fn(),
        update: jest.fn(),
        updateMany: jest.fn(),
      },
    };

    gatewayMock = {
      emitNewOrderNotification: jest.fn(),
      emitUserNotification: jest.fn(),
    };

    service = new NotificationsService(prismaMock, gatewayMock);
  });

  describe('notifyNewOrder', () => {
    it('membuat notifikasi di database untuk pegawai aktif dan mengirim event real-time new_order_notification', async () => {
      prismaMock.user.findMany.mockResolvedValue([{ id: 'emp-1' }, { id: 'emp-2' }]);
      prismaMock.notification.create
        .mockResolvedValueOnce({
          id: 'notif-1',
          userId: 'emp-1',
          type: NotificationType.NEW_ORDER,
          title: 'Pesanan Baru Masuk',
          message: 'Pesanan ORD-001 dari Pak Budi (20 kg) menunggu untuk diproses.',
          isRead: false,
          orderId: 'order-1',
          orderNumber: 'ORD-001',
          createdAt: new Date(),
        })
        .mockResolvedValueOnce({
          id: 'notif-2',
          userId: 'emp-2',
          type: NotificationType.NEW_ORDER,
          title: 'Pesanan Baru Masuk',
          message: 'Pesanan ORD-001 dari Pak Budi (20 kg) menunggu untuk diproses.',
          isRead: false,
          orderId: 'order-1',
          orderNumber: 'ORD-001',
          createdAt: new Date(),
        });

      const created = await service.notifyNewOrder({
        orderId: 'order-1',
        orderNumber: 'ORD-001',
        customerName: 'Pak Budi',
        weightKg: 20,
        totalAmount: 500000,
      });

      expect(created).toHaveLength(2);
      expect(prismaMock.user.findMany).toHaveBeenCalledWith({
        where: { role: UserRole.EMPLOYEE, isActive: true },
        select: { id: true },
      });
      expect(gatewayMock.emitNewOrderNotification).toHaveBeenCalledTimes(2);
      expect(gatewayMock.emitNewOrderNotification).toHaveBeenCalledWith(
        'emp-1',
        expect.objectContaining({
          notificationId: 'notif-1',
          orderNumber: 'ORD-001',
          customerName: 'Pak Budi',
        }),
      );
    });
  });

  describe('read management & ownership', () => {
    it('menandai satu notifikasi sebagai sudah dibaca', async () => {
      const unread = {
        id: 'notif-1',
        userId: 'emp-1',
        isRead: false,
      };
      prismaMock.notification.findUnique.mockResolvedValue(unread);
      prismaMock.notification.update.mockResolvedValue({
        ...unread,
        isRead: true,
        readAt: new Date(),
      });

      const updated = await service.markAsRead('emp-1', 'notif-1');
      expect(updated.isRead).toBe(true);
      expect(prismaMock.notification.update).toHaveBeenCalledWith(
        expect.objectContaining({
          where: { id: 'notif-1' },
          data: expect.objectContaining({ isRead: true }),
        }),
      );
    });

    it('menandai seluruh notifikasi pengguna sebagai sudah dibaca', async () => {
      prismaMock.notification.updateMany.mockResolvedValue({ count: 3 });

      const result = await service.markAllAsRead('emp-1');
      expect(result.updatedCount).toBe(3);
    });

    it('menolak akses notifikasi milik pegawai lain (403)', async () => {
      prismaMock.notification.findUnique.mockResolvedValue({
        id: 'notif-other',
        userId: 'emp-2',
      });

      await expect(
        service.findOneForUser('emp-1', 'notif-other'),
      ).rejects.toThrow(ForbiddenException);
    });

    it('mengembalikan 404 ketika notifikasi tidak ditemukan', async () => {
      prismaMock.notification.findUnique.mockResolvedValue(null);

      await expect(
        service.findOneForUser('emp-1', 'notif-missing'),
      ).rejects.toThrow(NotFoundException);
    });

    it('mengembalikan data banner pesanan baru dan jumlah belum dibaca', async () => {
      const bannerNotif = {
        id: 'notif-banner',
        userId: 'emp-1',
        type: NotificationType.NEW_ORDER,
        orderNumber: 'ORD-2612-01',
        isRead: false,
      };
      prismaMock.notification.findMany
        .mockResolvedValueOnce([bannerNotif])
        .mockResolvedValueOnce([bannerNotif]);
      prismaMock.notification.count.mockResolvedValue(1);

      const latest = await service.findLatestForUser('emp-1', 5);
      expect(latest.hasNewOrderBanner).toBe(true);
      expect(latest.newOrderBanner).toEqual(bannerNotif);
      expect(latest.unreadCount).toBe(1);
    });
  });
});
