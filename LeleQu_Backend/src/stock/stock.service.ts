import { BadRequestException, Injectable } from '@nestjs/common';
import { StockMutationType } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { CreateStockMutationDto } from './dto/create-stock-mutation.dto';

@Injectable()
export class StockService {
    constructor(private readonly prisma: PrismaService) { }

    async getSummary() {
        const [inAgg, outAgg] = await Promise.all([
            this.prisma.stockMutation.aggregate({
                where: { type: StockMutationType.IN },
                _sum: { weightKg: true },
            }),
            this.prisma.stockMutation.aggregate({
                where: { type: StockMutationType.OUT },
                _sum: { weightKg: true },
            }),
        ]);

        const totalInKg = inAgg._sum.weightKg ?? 0;
        const totalOutKg = outAgg._sum.weightKg ?? 0;
        const availableStockKg = totalInKg - totalOutKg;

        return {
            availableStockKg,
            totalInKg,
            totalOutKg,
        };
    }

    async findAllMutations(type?: StockMutationType) {
        return this.prisma.stockMutation.findMany({
            where: type ? { type } : undefined,
            include: {
                order: {
                    select: {
                        id: true,
                        orderNumber: true,
                        customerName: true,
                        status: true,
                    },
                },
                createdBy: {
                    select: {
                        id: true,
                        fullName: true,
                        role: true,
                    },
                },
            },
            orderBy: { createdAt: 'desc' },
        });
    }

    async createMutation(dto: CreateStockMutationDto) {
        return this.prisma.$transaction(async (tx) => {
            if (dto.type === StockMutationType.OUT) {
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
                if (available < dto.weightKg) {
                    throw new BadRequestException(
                        `Stok tidak mencukupi (tersedia ${available} kg, diminta ${dto.weightKg} kg)`,
                    );
                }
            }

            return tx.stockMutation.create({
                data: {
                    type: dto.type,
                    title: dto.title,
                    weightKg: dto.weightKg,
                    orderId: dto.orderId,
                    createdById: dto.createdById,
                },
            });
        });
    }
}