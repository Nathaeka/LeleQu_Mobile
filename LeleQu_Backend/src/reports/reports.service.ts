// Assisted-by: Antigravity:gemini-4-neon (2026-12-17)
import { Injectable } from '@nestjs/common';
import { OrderStatus, StockMutationType } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ReportsService {
  constructor(private readonly prisma: PrismaService) {}

  async getDashboard() {
    const now = new Date();
    const startOfMonth = new Date(now.getFullYear(), now.getMonth(), 1);

    const [
      completedMonthlyOrders,
      activeOrdersCount,
      waitingPickupCount,
      stockInAgg,
      stockOutAgg,
      recentOrders,
    ] = await Promise.all([
      this.prisma.order.aggregate({
        where: {
          status: OrderStatus.SELESAI,
          createdAt: { gte: startOfMonth },
        },
        _sum: { totalAmount: true },
        _count: { id: true },
      }),
      this.prisma.order.count({
        where: {
          status: { in: [OrderStatus.DIPROSES, OrderStatus.MENUNGGU] },
        },
      }),
      this.prisma.order.count({
        where: { status: OrderStatus.MENUNGGU },
      }),
      this.prisma.stockMutation.aggregate({
        where: { type: StockMutationType.IN },
        _sum: { weightKg: true },
      }),
      this.prisma.stockMutation.aggregate({
        where: { type: StockMutationType.OUT },
        _sum: { weightKg: true },
      }),
      this.prisma.order.findMany({
        take: 3,
        orderBy: { createdAt: 'desc' },
      }),
    ]);

    const currentStockKg = Math.max(
      0,
      (stockInAgg._sum.weightKg ?? 0) - (stockOutAgg._sum.weightKg ?? 0),
    );

    return {
      monthlyRevenue: completedMonthlyOrders._sum.totalAmount ?? 0,
      completedOrdersThisMonth: completedMonthlyOrders._count.id,
      currentStockKg,
      activeOrdersCount,
      waitingPickupCount,
      recentOrders,
    };
  }

  async getIncome(period: 'today' | 'month' | 'all' = 'month') {
    const now = new Date();
    let gte: Date | undefined;

    if (period === 'today') {
      gte = new Date(now.getFullYear(), now.getMonth(), now.getDate());
    } else if (period === 'month') {
      gte = new Date(now.getFullYear(), now.getMonth(), 1);
    }

    const orders = await this.prisma.order.findMany({
      where: {
        status: OrderStatus.SELESAI,
        ...(gte ? { createdAt: { gte } } : {}),
      },
      orderBy: { createdAt: 'desc' },
    });

    const totalRevenue = orders.reduce((sum, o) => sum + o.totalAmount, 0);
    const totalWeightKg = orders.reduce((sum, o) => sum + o.weightKg, 0);

    return {
      period,
      totalRevenue,
      totalWeightKg,
      transactionCount: orders.length,
      transactions: orders,
    };
  }

  async getHistory(category: 'all' | 'stock' | 'sales' = 'all') {
    const [stockMutations, orders] = await Promise.all([
      category === 'sales'
        ? Promise.resolve([])
        : this.prisma.stockMutation.findMany({
            orderBy: { createdAt: 'desc' },
            take: 50,
          }),
      category === 'stock'
        ? Promise.resolve([])
        : this.prisma.order.findMany({
            orderBy: { createdAt: 'desc' },
            take: 50,
          }),
    ]);

    return {
      category,
      stockMutations,
      orders,
    };
  }
}
