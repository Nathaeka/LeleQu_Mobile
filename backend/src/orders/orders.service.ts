import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  OrderStatus,
  PaymentStatus,
  ProductType,
  StockMutationType,
} from '@prisma/client';
import { AuthUserPayload } from '../common/decorators/current-user.decorator';
import { PrismaService } from '../prisma/prisma.service';
import { CreateOrderDto } from './dto/create-order.dto';
import { UpdateOrderDto } from './dto/update-order.dto';

const orderInclude = {
  createdBy: {
    select: { id: true, fullName: true, username: true },
  },
  stockMutations: {
    orderBy: { createdAt: 'desc' as const },
  },
};

@Injectable()
export class OrdersService {
  constructor(private readonly prisma: PrismaService) {}

  private generateOrderNumber(): string {
    const now = new Date();
    const year = now.getFullYear();
    const month = String(now.getMonth() + 1).padStart(2, '0');
    const day = String(now.getDate()).padStart(2, '0');
    const suffix = String(Math.floor(1000 + Math.random() * 9000));
    return `#ORD-${year}-${month}${day}-${suffix}`;
  }

  findAll(filters?: {
    status?: OrderStatus;
    paymentStatus?: PaymentStatus;
    productType?: ProductType;
  }) {
    return this.prisma.order.findMany({
      where: {
        ...(filters?.status ? { status: filters.status } : {}),
        ...(filters?.paymentStatus
          ? { paymentStatus: filters.paymentStatus }
          : {}),
        ...(filters?.productType ? { productType: filters.productType } : {}),
      },
      include: orderInclude,
      orderBy: { createdAt: 'desc' },
    });
  }

  async findOne(id: string) {
    const order = await this.prisma.order.findUnique({
      where: { id },
      include: orderInclude,
    });
    if (!order) {
      throw new NotFoundException(`Pesanan dengan id ${id} tidak ditemukan.`);
    }
    return order;
  }

  async create(dto: CreateOrderDto, user: AuthUserPayload) {
    const orderNumber = dto.orderNumber?.trim() || this.generateOrderNumber();
    const existing = await this.prisma.order.findUnique({
      where: { orderNumber },
    });
    if (existing) {
      throw new ConflictException(
        `Nomor pesanan ${orderNumber} sudah digunakan.`,
      );
    }

    const totalAmount =
      dto.totalAmount ?? Math.round(dto.weightKg * dto.pricePerKg);
    const status = dto.status ?? OrderStatus.DIPROSES;

    return this.prisma.$transaction(async (tx) => {
      const order = await tx.order.create({
        data: {
          orderNumber,
          customerName: dto.customerName.trim(),
          customerPhone: dto.customerPhone.trim(),
          customerType: dto.customerType?.trim() || 'Pesanan WhatsApp',
          productType: dto.productType ?? ProductType.LELE_SEGAR,
          productDetail: dto.productDetail?.trim(),
          weightKg: dto.weightKg,
          pricePerKg: dto.pricePerKg,
          totalAmount,
          dpAmount: dto.dpAmount ?? 0,
          paymentMethod: dto.paymentMethod,
          paymentStatus: dto.paymentStatus,
          status,
          pickupAt: dto.pickupAt ? new Date(dto.pickupAt) : undefined,
          scheduleNote: dto.scheduleNote?.trim(),
          createdById: user.userId,
        },
        include: orderInclude,
      });

      await tx.notification.create({
        data: {
          title: 'Pesanan Baru',
          message: `Pesanan ${order.orderNumber} dari ${order.customerName} (${order.weightKg} kg)`,
          orderId: order.id,
        },
      });

      if (status === OrderStatus.SELESAI) {
        await tx.stockMutation.create({
          data: {
            type: StockMutationType.OUT,
            title: `Pesanan ${order.customerName}`,
            weightKg: order.weightKg,
            orderId: order.id,
            createdById: user.userId,
          },
        });
      }

      return order;
    });
  }

  async update(id: string, dto: UpdateOrderDto, user: AuthUserPayload) {
    const existing = await this.prisma.order.findUnique({ where: { id } });
    if (!existing) {
      throw new NotFoundException(`Pesanan dengan id ${id} tidak ditemukan.`);
    }

    const nextWeightKg = dto.weightKg ?? existing.weightKg;
    const nextPricePerKg = dto.pricePerKg ?? existing.pricePerKg;
    const nextTotalAmount =
      dto.totalAmount ??
      (dto.weightKg !== undefined || dto.pricePerKg !== undefined
        ? Math.round(nextWeightKg * nextPricePerKg)
        : existing.totalAmount);

    const nextStatus = dto.status ?? existing.status;
    const nextCustomerName =
      dto.customerName !== undefined
        ? dto.customerName.trim()
        : existing.customerName;

    let nextPaymentStatus = dto.paymentStatus;
    let nextScheduleNote = dto.scheduleNote?.trim();

    if (dto.status === OrderStatus.SELESAI) {
      if (nextPaymentStatus === undefined) {
        nextPaymentStatus = PaymentStatus.LUNAS;
      }
      if (nextScheduleNote === undefined) {
        nextScheduleNote = 'Selesai diambil • Terbayar';
      }
    } else if (dto.status === OrderStatus.DIBATALKAN) {
      if (nextPaymentStatus === undefined) {
        nextPaymentStatus = PaymentStatus.DIBATALKAN;
      }
      if (nextScheduleNote === undefined) {
        nextScheduleNote = 'Stok dikembalikan';
      }
    }

    return this.prisma.$transaction(async (tx) => {
      const updated = await tx.order.update({
        where: { id },
        data: {
          ...(dto.customerName !== undefined
            ? { customerName: nextCustomerName }
            : {}),
          ...(dto.customerPhone !== undefined
            ? { customerPhone: dto.customerPhone.trim() }
            : {}),
          ...(dto.customerType !== undefined
            ? { customerType: dto.customerType.trim() }
            : {}),
          ...(dto.productType !== undefined
            ? { productType: dto.productType }
            : {}),
          ...(dto.productDetail !== undefined
            ? { productDetail: dto.productDetail.trim() }
            : {}),
          weightKg: nextWeightKg,
          pricePerKg: nextPricePerKg,
          totalAmount: nextTotalAmount,
          ...(dto.dpAmount !== undefined ? { dpAmount: dto.dpAmount } : {}),
          ...(dto.paymentMethod !== undefined
            ? { paymentMethod: dto.paymentMethod }
            : {}),
          ...(nextPaymentStatus !== undefined
            ? { paymentStatus: nextPaymentStatus }
            : {}),
          status: nextStatus,
          ...(dto.pickupAt !== undefined
            ? { pickupAt: new Date(dto.pickupAt) }
            : {}),
          ...(nextScheduleNote !== undefined
            ? { scheduleNote: nextScheduleNote }
            : {}),
        },
        include: orderInclude,
      });

      if (
        existing.status !== OrderStatus.SELESAI &&
        nextStatus === OrderStatus.SELESAI
      ) {
        await tx.stockMutation.create({
          data: {
            type: StockMutationType.OUT,
            title: `Pesanan ${nextCustomerName}`,
            weightKg: nextWeightKg,
            orderId: id,
            createdById: user.userId,
          },
        });
      } else if (
        existing.status === OrderStatus.SELESAI &&
        nextStatus !== OrderStatus.SELESAI
      ) {
        await tx.stockMutation.create({
          data: {
            type: StockMutationType.IN,
            title: `Pengembalian (${nextCustomerName})`,
            weightKg: existing.weightKg,
            orderId: id,
            createdById: user.userId,
          },
        });
      }

      return updated;
    });
  }

  async remove(id: string) {
    const existing = await this.prisma.order.findUnique({ where: { id } });
    if (!existing) {
      throw new NotFoundException(`Pesanan dengan id ${id} tidak ditemukan.`);
    }

    await this.prisma.order.delete({ where: { id } });
    return { message: `Pesanan ${existing.orderNumber} berhasil dihapus.`, id };
  }
}
