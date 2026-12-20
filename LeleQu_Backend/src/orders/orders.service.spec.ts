import {
  BadRequestException,
  ForbiddenException,
  NotFoundException,
} from '@nestjs/common';
import { OrderStatus, StockMutationType, UserRole } from '@prisma/client';
import { EmployeeOrderTargetStatus } from './dto/update-order-status.dto';
import { OrdersService } from './orders.service';

describe('OrdersService', () => {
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

  let prismaMock: any;
  let notificationsMock: any;
  let service: OrdersService;

  beforeEach(() => {
    prismaMock = {
      user: {
        findUnique: jest.fn(),
      },
      order: {
        create: jest.fn(),
        findMany: jest.fn(),
        findUnique: jest.fn(),
        findUniqueOrThrow: jest.fn(),
        count: jest.fn(),
        update: jest.fn(),
      },
      orderStatusHistory: {
        create: jest.fn(),
      },
      stockMutation: {
        findFirst: jest.fn(),
        create: jest.fn(),
      },
      $transaction: jest.fn((cb: (tx: any) => Promise<any>) => cb(prismaMock)),
    };

    notificationsMock = {
      notifyNewOrder: jest.fn().mockResolvedValue([]),
    };

    service = new OrdersService(prismaMock, notificationsMock);
  });

  describe('createOrder', () => {
    it('membuat pesanan baru beserta items, riwayat awal, dan memicu notifikasi pesanan baru', async () => {
      const createdOrder = {
        id: 'order-1',
        orderNumber: 'ORD-261220-1234',
        customerName: 'Warung Pak Budi',
        customerPhone: '08123456789',
        weightKg: 25,
        totalAmount: 625000,
        status: OrderStatus.MENUNGGU,
        assignedEmployeeId: null,
        items: [{ productName: 'Lele Segar', quantityKg: 25, unitPrice: 25000, subtotal: 625000 }],
        statusHistories: [{ newStatus: OrderStatus.MENUNGGU }],
      };
      prismaMock.order.create.mockResolvedValue(createdOrder);

      const result = await service.createOrder(managerUser, {
        customerName: 'Warung Pak Budi',
        customerPhone: '08123456789',
        items: [
          {
            productName: 'Lele Segar',
            quantityKg: 25,
            unitPrice: 25000,
          },
        ],
      });

      expect(result.data.status).toBe(OrderStatus.MENUNGGU);
      expect(result.data.statusLabel).toBe('Menunggu');
      expect(notificationsMock.notifyNewOrder).toHaveBeenCalledWith(
        expect.objectContaining({
          orderId: 'order-1',
          orderNumber: 'ORD-261220-1234',
          customerName: 'Warung Pak Budi',
          weightKg: 25,
          totalAmount: 625000,
        }),
      );
    });
  });

  describe('findAll', () => {
    it('memfilter pesanan sesuai hak akses pegawai, status, pencarian, dan pagination', async () => {
      prismaMock.order.findMany.mockResolvedValue([
        {
          id: 'order-1',
          orderNumber: 'ORD-2612-01',
          customerName: 'Bu Siti',
          status: OrderStatus.MENUNGGU,
          assignedEmployeeId: 'emp-1',
        },
      ]);
      prismaMock.order.count.mockResolvedValue(1);

      const res = await service.findAll(employeeUser, {
        status: OrderStatus.MENUNGGU,
        search: 'Siti',
        page: 1,
        limit: 10,
      });

      expect(res.data).toHaveLength(1);
      expect(res.meta).toEqual({
        total: 1,
        page: 1,
        limit: 10,
        totalPages: 1,
      });
      expect(prismaMock.order.findMany).toHaveBeenCalledWith(
        expect.objectContaining({
          where: {
            AND: [
              {
                OR: [
                  { assignedEmployeeId: 'emp-1' },
                  { assignedEmployeeId: null },
                ],
              },
              { status: OrderStatus.MENUNGGU },
              {
                OR: [
                  { orderNumber: { contains: 'Siti', mode: 'insensitive' } },
                  { customerName: { contains: 'Siti', mode: 'insensitive' } },
                ],
              },
            ],
          },
        }),
      );
    });
  });

  describe('updateStatus', () => {
    it('mengubah status MENUNGGU -> DIPROSES dalam transaksi dan mencatat OrderStatusHistory', async () => {
      const order = {
        id: 'order-1',
        orderNumber: 'ORD-2612-01',
        customerName: 'Bu Siti',
        weightKg: 15,
        status: OrderStatus.MENUNGGU,
        assignedEmployeeId: null,
      };
      prismaMock.order.findUnique.mockResolvedValue(order);
      prismaMock.order.findUniqueOrThrow.mockResolvedValue({
        ...order,
        status: OrderStatus.DIPROSES,
        assignedEmployeeId: 'emp-1',
      });

      const res = await service.updateStatus(employeeUser, 'order-1', {
        status: EmployeeOrderTargetStatus.DIPROSES,
        note: 'Sedang disortir',
      });

      expect(res.data.status).toBe(OrderStatus.DIPROSES);
      expect(prismaMock.order.update).toHaveBeenCalledWith({
        where: { id: 'order-1' },
        data: { status: OrderStatus.DIPROSES, assignedEmployeeId: 'emp-1' },
      });
      expect(prismaMock.orderStatusHistory.create).toHaveBeenCalledWith({
        data: {
          orderId: 'order-1',
          previousStatus: OrderStatus.MENUNGGU,
          newStatus: OrderStatus.DIPROSES,
          changedById: 'emp-1',
          note: 'Sedang disortir',
        },
      });
    });

    it('mengubah status DIPROSES -> SELESAI dan mencatat mutasi stok keluar', async () => {
      const order = {
        id: 'order-1',
        orderNumber: 'ORD-2612-01',
        customerName: 'Bu Siti',
        weightKg: 15,
        status: OrderStatus.DIPROSES,
        assignedEmployeeId: 'emp-1',
      };
      prismaMock.order.findUnique.mockResolvedValue(order);
      prismaMock.stockMutation.findFirst.mockResolvedValue(null);
      prismaMock.order.findUniqueOrThrow.mockResolvedValue({
        ...order,
        status: OrderStatus.SELESAI,
      });

      const res = await service.updateStatus(employeeUser, 'order-1', {
        status: EmployeeOrderTargetStatus.SELESAI,
      });

      expect(res.data.status).toBe(OrderStatus.SELESAI);
      expect(prismaMock.stockMutation.create).toHaveBeenCalledWith(
        expect.objectContaining({
          data: expect.objectContaining({
            type: StockMutationType.OUT,
            orderId: 'order-1',
            weightKg: 15,
          }),
        }),
      );
    });

    it('menolak transisi status tidak valid (MENUNGGU -> SELESAI) (400)', async () => {
      prismaMock.order.findUnique.mockResolvedValue({
        id: 'order-1',
        orderNumber: 'ORD-2612-01',
        status: OrderStatus.MENUNGGU,
        assignedEmployeeId: 'emp-1',
      });

      await expect(
        service.updateStatus(employeeUser, 'order-1', {
          status: EmployeeOrderTargetStatus.SELESAI,
        }),
      ).rejects.toThrow(BadRequestException);
    });

    it('menolak pegawai mengubah pesanan milik pegawai lain (403)', async () => {
      prismaMock.order.findUnique.mockResolvedValue({
        id: 'order-2',
        orderNumber: 'ORD-2612-02',
        status: OrderStatus.MENUNGGU,
        assignedEmployeeId: 'emp-other',
      });

      await expect(
        service.updateStatus(employeeUser, 'order-2', {
          status: EmployeeOrderTargetStatus.DIPROSES,
        }),
      ).rejects.toThrow(ForbiddenException);
    });

    it('menolak jika pesanan tidak ditemukan (404)', async () => {
      prismaMock.order.findUnique.mockResolvedValue(null);

      await expect(
        service.findOne(employeeUser, 'missing-order'),
      ).rejects.toThrow(NotFoundException);
    });
  });
});
