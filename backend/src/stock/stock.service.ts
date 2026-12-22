import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { StockMutationType } from '@prisma/client';
import { AuthUserPayload } from '../common/decorators/current-user.decorator';
import { PrismaService } from '../prisma/prisma.service';
import { CreateStockMutationDto } from './dto/create-stock-mutation.dto';

const stockMutationInclude = {
  order: {
    select: { id: true, orderNumber: true, customerName: true, status: true },
  },
  createdBy: {
    select: { id: true, fullName: true, username: true },
  },
};

@Injectable()
export class StockService {
  constructor(private readonly prisma: PrismaService) {}

  async getSummary() {
    const [stockInAgg, stockOutAgg, recentMutations] = await Promise.all([
      this.prisma.stockMutation.aggregate({
        where: { type: StockMutationType.IN },
        _sum: { weightKg: true },
      }),
      this.prisma.stockMutation.aggregate({
        where: { type: StockMutationType.OUT },
        _sum: { weightKg: true },
      }),
      this.prisma.stockMutation.findMany({
        take: 20,
        orderBy: { createdAt: 'desc' },
        include: stockMutationInclude,
      }),
    ]);

    const totalStockInKg = stockInAgg._sum.weightKg ?? 0;
    const totalStockOutKg = stockOutAgg._sum.weightKg ?? 0;
    const currentStockKg = Math.max(0, totalStockInKg - totalStockOutKg);

    return {
      currentStockKg,
      totalStockInKg,
      totalStockOutKg,
      recentMutations,
    };
  }

  findAllMutations(type?: StockMutationType) {
    return this.prisma.stockMutation.findMany({
      where: {
        ...(type ? { type } : {}),
      },
      include: stockMutationInclude,
      orderBy: { createdAt: 'desc' },
    });
  }

  async createMutation(dto: CreateStockMutationDto, user: AuthUserPayload) {
    if (dto.orderId) {
      const order = await this.prisma.order.findUnique({
        where: { id: dto.orderId },
      });
      if (!order) {
        throw new NotFoundException(
          `Pesanan dengan id ${dto.orderId} tidak ditemukan.`,
        );
      }
    }

    if (dto.type === StockMutationType.OUT) {
      const summary = await this.getSummary();
      if (dto.weightKg > summary.currentStockKg) {
        throw new BadRequestException(
          `Stok tidak mencukupi. Stok tersedia: ${summary.currentStockKg} kg.`,
        );
      }
    }

    return this.prisma.stockMutation.create({
      data: {
        type: dto.type,
        title: dto.title.trim(),
        weightKg: dto.weightKg,
        orderId: dto.orderId,
        createdById: user.userId,
      },
      include: stockMutationInclude,
    });
  }

  async removeMutation(id: string) {
    const existing = await this.prisma.stockMutation.findUnique({
      where: { id },
    });
    if (!existing) {
      throw new NotFoundException(
        `Mutasi stok dengan id ${id} tidak ditemukan.`,
      );
    }

    await this.prisma.stockMutation.delete({ where: { id } });
    return { message: 'Mutasi stok berhasil dihapus.', id };
  }
}
