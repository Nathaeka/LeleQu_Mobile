import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import {
  OrderStatus,
  PaymentMethod,
  PaymentStatus,
  Prisma,
  ProductType,
  StockMutationType,
  UserRole,
} from '@prisma/client';
import { AuthUserPayload } from '../common/decorators/current-user.decorator';
import { NotificationsService } from '../notifications/notifications.service';
import { PrismaService } from '../prisma/prisma.service';
import { CreateOrderDto } from './dto/create-order.dto';
import { QueryOrdersDto } from './dto/query-orders.dto';
import { UpdateOrderStatusDto } from './dto/update-order-status.dto';

const ORDER_INCLUDE = {
  items: {
    orderBy: { createdAt: 'asc' as const },
  },
  assignedEmployee: {
    select: {
      id: true,
      username: true,
      fullName: true,
      jobTitle: true,
    },
  },
  createdBy: {
    select: {
      id: true,
      username: true,
      fullName: true,
      role: true,
    },
  },
} satisfies Prisma.OrderInclude;

const ORDER_DETAIL_INCLUDE = {
  ...ORDER_INCLUDE,
  statusHistories: {
    orderBy: { changedAt: 'desc' as const },
    include: {
      changedBy: {
        select: {
          id: true,
          username: true,
          fullName: true,
          role: true,
        },
      },
    },
  },
} satisfies Prisma.OrderInclude;

const ALLOWED_STATUS_TRANSITIONS: Record<OrderStatus, OrderStatus[]> = {
  [OrderStatus.MENUNGGU]: [OrderStatus.DIPROSES],
  [OrderStatus.DIPROSES]: [OrderStatus.SELESAI],
  [OrderStatus.SELESAI]: [],
  [OrderStatus.DIBATALKAN]: [],
};

@Injectable()
export class OrdersService {
  private readonly logger = new Logger(OrdersService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
  ) {}

  private mapStatusLabel(status: OrderStatus): string {
    switch (status) {
      case OrderStatus.MENUNGGU:
        return 'Menunggu';
      case OrderStatus.DIPROSES:
        return 'Diproses';
      case OrderStatus.SELESAI:
        return 'Selesai';
      case OrderStatus.DIBATALKAN:
        return 'Dibatalkan';
    }
  }

  private formatOrder<T extends { status: OrderStatus }>(order: T) {
    return {
      ...order,
      statusLabel: this.mapStatusLabel(order.status),
    };
  }

  private generateOrderNumber(): string {
    const now = new Date();
    const yy = String(now.getFullYear()).slice(-2);
    const mm = String(now.getMonth() + 1).padStart(2, '0');
    const dd = String(now.getDate()).padStart(2, '0');
    const rand = String(Math.floor(1000 + Math.random() * 9000));
    return `ORD-${yy}${mm}${dd}-${rand}`;
  }

  private assertOrderAccess(
    user: AuthUserPayload,
    order: { assignedEmployeeId: string | null },
  ) {
    if (user.role !== UserRole.EMPLOYEE) {
      return;
    }

    if (
      order.assignedEmployeeId !== null &&
      order.assignedEmployeeId !== user.userId
    ) {
      throw new ForbiddenException(
        'Anda tidak berhak mengakses atau mengubah pesanan yang ditugaskan ke pegawai lain.',
      );
    }
  }

  async createOrder(actor: AuthUserPayload, dto: CreateOrderDto) {
    const hasItems = Array.isArray(dto.items) && dto.items.length > 0;

    if (!hasItems && (!dto.weightKg || !dto.pricePerKg)) {
      throw new BadRequestException(
        'Isi daftar items atau lengkapi weightKg dan pricePerKg.',
      );
    }

    if (dto.assignedEmployeeId) {
      const employee = await this.prisma.user.findUnique({
        where: { id: dto.assignedEmployeeId },
        select: { id: true, isActive: true },
      });
      if (!employee || !employee.isActive) {
        throw new NotFoundException(
          'Pegawai yang ditugaskan tidak ditemukan atau tidak aktif.',
        );
      }
    }

    const preparedItems = hasItems
      ? dto.items!.map((item) => ({
          productType: item.productType ?? dto.productType ?? ProductType.LELE_SEGAR,
          productName: item.productName,
          sizeGrade: item.sizeGrade ?? null,
          quantityKg: item.quantityKg,
          fishCount: item.fishCount ?? null,
          unitPrice: item.unitPrice,
          subtotal: Math.round(item.quantityKg * item.unitPrice),
        }))
      : [
          {
            productType: dto.productType ?? ProductType.LELE_SEGAR,
            productName: dto.productDetail ?? 'Lele Segar Konsumsi',
            sizeGrade: null,
            quantityKg: dto.weightKg!,
            fishCount: null,
            unitPrice: dto.pricePerKg!,
            subtotal: Math.round(dto.weightKg! * dto.pricePerKg!),
          },
        ];

    const totalWeightKg = Number(
      preparedItems
        .reduce((acc, item) => acc + item.quantityKg, 0)
        .toFixed(2),
    );
    const totalAmount = preparedItems.reduce(
      (acc, item) => acc + item.subtotal,
      0,
    );
    const avgPricePerKg =
      totalWeightKg > 0 ? Math.round(totalAmount / totalWeightKg) : 0;

    const orderNumber = this.generateOrderNumber();

    const created = await this.prisma.$transaction(async (tx) => {
      const order = await tx.order.create({
        data: {
          orderNumber,
          customerName: dto.customerName,
          customerPhone: dto.customerPhone,
          customerType: dto.customerType ?? 'Pesanan WhatsApp',
          productType:
            dto.productType ??
            preparedItems[0]?.productType ??
            ProductType.LELE_SEGAR,
          productDetail:
            dto.productDetail ??
            preparedItems.map((i) => `${i.productName} (${i.quantityKg} kg)`).join(', '),
          weightKg: totalWeightKg,
          pricePerKg: dto.pricePerKg ?? avgPricePerKg,
          totalAmount,
          dpAmount: dto.dpAmount ?? 0,
          paymentMethod: dto.paymentMethod ?? PaymentMethod.COD,
          paymentStatus: dto.paymentStatus ?? PaymentStatus.BELUM_LUNAS,
          status: OrderStatus.MENUNGGU,
          pickupAt: dto.pickupAt ? new Date(dto.pickupAt) : null,
          scheduleNote: dto.scheduleNote ?? dto.notes ?? null,
          createdById: actor.userId,
          assignedEmployeeId: dto.assignedEmployeeId ?? null,
          items: {
            create: preparedItems,
          },
          statusHistories: {
            create: {
              previousStatus: null,
              newStatus: OrderStatus.MENUNGGU,
              changedById: actor.userId,
              note: 'Pesanan baru masuk ke sistem.',
            },
          },
        },
        include: ORDER_DETAIL_INCLUDE,
      });

      return order;
    });

    await this.notificationsService.notifyNewOrder({
      orderId: created.id,
      orderNumber: created.orderNumber,
      customerName: created.customerName,
      weightKg: created.weightKg,
      totalAmount: created.totalAmount,
      assignedEmployeeId: created.assignedEmployeeId,
    });

    this.logger.log(
      `Pesanan baru ${created.orderNumber} dibuat oleh ${actor.username} (${created.weightKg} kg)`,
    );

    return {
      message: 'Pesanan berhasil dibuat dan notifikasi telah dikirim ke pegawai.',
      data: this.formatOrder(created),
    };
  }

  async findAll(user: AuthUserPayload, query: QueryOrdersDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 10;
    const skip = (page - 1) * limit;

    const conditions: Prisma.OrderWhereInput[] = [];

    if (user.role === UserRole.EMPLOYEE) {
      conditions.push({
        OR: [
          { assignedEmployeeId: user.userId },
          { assignedEmployeeId: null },
        ],
      });
    }

    if (query.status) {
      conditions.push({ status: query.status });
    }

    if (query.search?.trim()) {
      const keyword = query.search.trim();
      conditions.push({
        OR: [
          { orderNumber: { contains: keyword, mode: 'insensitive' } },
          { customerName: { contains: keyword, mode: 'insensitive' } },
        ],
      });
    }

    const where: Prisma.OrderWhereInput =
      conditions.length > 0 ? { AND: conditions } : {};

    const [orders, total] = await Promise.all([
      this.prisma.order.findMany({
        where,
        include: ORDER_INCLUDE,
        orderBy: { createdAt: 'desc' },
        skip,
        take: limit,
      }),
      this.prisma.order.count({ where }),
    ]);

    return {
      data: orders.map((o) => this.formatOrder(o)),
      meta: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async findOne(user: AuthUserPayload, id: string) {
    const order = await this.prisma.order.findUnique({
      where: { id },
      include: ORDER_DETAIL_INCLUDE,
    });

    if (!order) {
      throw new NotFoundException('Pesanan tidak ditemukan.');
    }

    this.assertOrderAccess(user, order);

    return this.formatOrder(order);
  }

  async updateStatus(
    user: AuthUserPayload,
    id: string,
    dto: UpdateOrderStatusDto,
  ) {
    const order = await this.prisma.order.findUnique({
      where: { id },
      include: ORDER_DETAIL_INCLUDE,
    });

    if (!order) {
      throw new NotFoundException('Pesanan tidak ditemukan.');
    }

    this.assertOrderAccess(user, order);

    const targetStatus = dto.status as unknown as OrderStatus;

    if (order.status === targetStatus) {
      throw new BadRequestException(
        `Pesanan sudah berada pada status ${this.mapStatusLabel(order.status)}.`,
      );
    }

    const allowedNext = ALLOWED_STATUS_TRANSITIONS[order.status] ?? [];
    if (!allowedNext.includes(targetStatus)) {
      const allowedText =
        allowedNext.length > 0
          ? allowedNext.map((s) => this.mapStatusLabel(s)).join(', ')
          : 'tidak ada perubahan status lanjutan';
      throw new BadRequestException(
        `Transisi status dari ${this.mapStatusLabel(order.status)} ke ${this.mapStatusLabel(targetStatus)} tidak diperbolehkan. Status tujuan yang valid: ${allowedText}.`,
      );
    }

    const updated = await this.prisma.$transaction(async (tx) => {
      const assignEmployee =
        user.role === UserRole.EMPLOYEE && !order.assignedEmployeeId
          ? { assignedEmployeeId: user.userId }
          : {};

      await tx.order.update({
        where: { id: order.id },
        data: {
          status: targetStatus,
          ...assignEmployee,
        },
      });

      await tx.orderStatusHistory.create({
        data: {
          orderId: order.id,
          previousStatus: order.status,
          newStatus: targetStatus,
          changedById: user.userId,
          note:
            dto.note ??
            `Status diubah dari ${this.mapStatusLabel(order.status)} ke ${this.mapStatusLabel(targetStatus)}.`,
        },
      });

      if (targetStatus === OrderStatus.SELESAI) {
        const existingOut = await tx.stockMutation.findFirst({
          where: {
            orderId: order.id,
            type: StockMutationType.OUT,
          },
        });

        if (!existingOut) {
          await tx.stockMutation.create({
            data: {
              type: StockMutationType.OUT,
              title: `Pesanan Selesai ${order.orderNumber} - ${order.customerName}`,
              weightKg: order.weightKg,
              orderId: order.id,
              createdById: user.userId,
            },
          });
        }
      }

      return tx.order.findUniqueOrThrow({
        where: { id: order.id },
        include: ORDER_DETAIL_INCLUDE,
      });
    });

    this.logger.log(
      `Status pesanan ${order.orderNumber} diubah oleh ${user.username}: ${order.status} -> ${targetStatus}`,
    );

    return {
      message: `Status pesanan berhasil diperbarui menjadi ${this.mapStatusLabel(targetStatus)}.`,
      data: this.formatOrder(updated),
    };
  }
}
