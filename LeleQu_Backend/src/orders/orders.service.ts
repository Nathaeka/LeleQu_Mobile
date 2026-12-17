import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { OrderStatus, PaymentStatus, StockMutationType } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { CreateOrderDto } from './dto/create-order.dto';

@Injectable()
export class OrdersService {
    constructor(private readonly prisma: PrismaService) { }

    async findAll(status?: OrderStatus, search?: string) {
        return this.prisma.order.findMany({
            where: {
                ...(status ? { status } : {}),
                ...(search
                    ? {
                        OR: [
                            { customerName: { contains: search, mode: 'insensitive' } },
                            { orderNumber: { contains: search, mode: 'insensitive' } },
                        ],
                    }
                    : {}),
            },
            include: {
                createdBy: {
                    select: { id: true, fullName: true, role: true },
                },
                stockMutations: true,
            },
            orderBy: { createdAt: 'desc' },
        });
    }

    async findOne(id: string) {
        const order = await this.prisma.order.findUnique({
            where: { id },
            include: {
                createdBy: {
                    select: { id: true, fullName: true, role: true },
                },
                stockMutations: true,
            },
        });

        if (!order) {
            throw new NotFoundException(`Pesanan dengan ID ${id} tidak ditemukan`);
        }

        return order;
    }

    async create(dto: CreateOrderDto) {
        const totalAmount = Math.round(dto.weightKg * dto.pricePerKg);
        const count = await this.prisma.order.count();
        const orderNumber = `#ORD-${new Date().getFullYear()}-${String(count + 1).padStart(4, '0')}`;

        return this.prisma.order.create({
            data: {
                orderNumber,
                customerName: dto.customerName,
                customerPhone: dto.customerPhone,
                customerType: dto.customerType ?? 'Pesanan WhatsApp',
                productType: dto.productType,
                productDetail: dto.productDetail,
                weightKg: dto.weightKg,
                pricePerKg: dto.pricePerKg,
                totalAmount,
                dpAmount: dto.dpAmount ?? 0,
                paymentMethod: dto.paymentMethod,
                paymentStatus: dto.paymentStatus,
                pickupAt: dto.pickupAt ? new Date(dto.pickupAt) : undefined,
                scheduleNote: dto.scheduleNote,
                createdById: dto.createdById,
            },
        });
    }

    async updateStatus(id: string, newStatus: OrderStatus) {
        return this.prisma.$transaction(async (tx) => {
            const order = await tx.order.findUnique({
                where: { id },
                include: { stockMutations: true },
            });

            if (!order) {
                throw new NotFoundException(`Pesanan dengan ID ${id} tidak ditemukan`);
            }

            if (order.status === OrderStatus.SELESAI && newStatus === OrderStatus.SELESAI) {
                throw new BadRequestException('Pesanan ini sudah berstatus SELESAI');
            }

            // Potong stok otomatis saat status berubah menjadi SELESAI
            if (newStatus === OrderStatus.SELESAI && order.status !== OrderStatus.SELESAI) {
                const [inAgg, outAgg] = await Promise.all([
                    tx.stockMutation.aggregate({
                        where: { type: StockMutationType.IN },
                        _sum: { weightKg: true },
                    }),
                    tx.stockMutation.aggregate({
                        where: { type: StockMutationType.OUT },
                        _sum: { weightKg: true },
                    }),
                ]);

                const available = (inAgg._sum.weightKg ?? 0) - (outAgg._sum.weightKg ?? 0);
                if (available < order.weightKg) {
                    throw new BadRequestException(
                        `Stok tidak cukup untuk menyelesaikan pesanan (tersisa ${available} kg, butuh ${order.weightKg} kg)`,
                    );
                }

                await tx.stockMutation.create({
                    data: {
                        type: StockMutationType.OUT,
                        title: `Pesanan ${order.orderNumber} - ${order.customerName}`,
                        weightKg: order.weightKg,
                        orderId: order.id,
                        createdById: order.createdById,
                    },
                });
            }

            return tx.order.update({
                where: { id },
                data: {
                    status: newStatus,
                    ...(newStatus === OrderStatus.DIBATALKAN
                        ? { paymentStatus: PaymentStatus.DIBATALKAN }
                        : {}),
                },
                include: {
                    stockMutations: true,
                },
            });
        });
    }
}