import {
    BadRequestException,
    Injectable,
    NotFoundException,
} from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { CreateMonitoringDto } from './dto/create-monitoring.dto';
import { MonitoringQueryDto } from './dto/monitoring-query.dto';

@Injectable()
export class MonitoringService {
    constructor(private readonly prisma: PrismaService) { }

    async create(dto: CreateMonitoringDto, officerId: string) {
        const pond = await this.prisma.pond.findUnique({
            where: { id: dto.pondId },
        });
        if (!pond) {
            throw new NotFoundException(`Kolam dengan ID ${dto.pondId} tidak ditemukan.`);
        }

        if (dto.periodId) {
            const period = await this.prisma.cultivationPeriod.findUnique({
                where: { id: dto.periodId },
            });
            if (!period) {
                throw new NotFoundException(`Periode dengan ID ${dto.periodId} tidak ditemukan.`);
            }
            if (period.pondId !== dto.pondId) {
                throw new BadRequestException('Periode tidak sesuai dengan kolam yang dipilih.');
            }
        }

        return this.prisma.$transaction(async (tx) => {
            const log = await tx.monitoringLog.create({
                data: {
                    pondId: dto.pondId,
                    periodId: dto.periodId ?? null,
                    officerId,
                    recordedAt: dto.recordedAt ? new Date(dto.recordedAt) : new Date(),
                    waterTempC: dto.waterTempC,
                    waterPh: dto.waterPh,
                    waterCondition: dto.waterCondition.trim(),
                    waterCleanliness: dto.waterCleanliness?.trim() ?? null,
                    fishActivity: dto.fishActivity.trim(),
                    fishAppetite: dto.fishAppetite.trim(),
                    feedResponse: dto.feedResponse?.trim() ?? null,
                    physicalCondition: dto.physicalCondition?.trim() ?? null,
                    symptoms: dto.symptoms?.trim() ?? null,
                    suspectedIssue: dto.suspectedIssue?.trim() ?? null,
                    feedGiven: dto.feedGiven ?? false,
                    feedAmountKg: dto.feedAmountKg ?? 0,
                    feedTimeLabel: dto.feedTimeLabel?.trim() ?? null,
                    mortalityCount: dto.mortalityCount ?? 0,
                    resultStatus: dto.resultStatus,
                    notes: dto.notes?.trim() ?? null,
                },
                include: {
                    pond: { select: { id: true, code: true, name: true } },
                    period: { select: { id: true, periodNumber: true, status: true } },
                    officer: { select: { id: true, fullName: true, username: true } },
                },
            });

            await tx.pond.update({
                where: { id: dto.pondId },
                data: { healthStatus: dto.resultStatus },
            });

            if (dto.periodId && (dto.mortalityCount ?? 0) > 0) {
                await tx.cultivationPeriod.update({
                    where: { id: dto.periodId },
                    data: {
                        totalMortalityCount: { increment: dto.mortalityCount ?? 0 },
                        estimatedFishCount: { decrement: dto.mortalityCount ?? 0 },
                    },
                });
            }

            return log;
        });
    }

    async findAll(query: MonitoringQueryDto) {
        const where: Prisma.MonitoringLogWhereInput = {};

        if (query.pondId) where.pondId = query.pondId;
        if (query.periodId) where.periodId = query.periodId;

        if (query.date) {
            const start = new Date(query.date);
            start.setHours(0, 0, 0, 0);
            const end = new Date(start);
            end.setDate(end.getDate() + 1);
            where.recordedAt = { gte: start, lt: end };
        }

        return this.prisma.monitoringLog.findMany({
            where,
            orderBy: { recordedAt: 'desc' },
            include: {
                pond: { select: { id: true, code: true, name: true } },
                period: { select: { id: true, periodNumber: true, status: true } },
                officer: { select: { id: true, fullName: true, username: true } },
            },
        });
    }

    async findOne(id: string) {
        const log = await this.prisma.monitoringLog.findUnique({
            where: { id },
            include: {
                pond: { select: { id: true, code: true, name: true } },
                period: { select: { id: true, periodNumber: true, status: true } },
                officer: { select: { id: true, fullName: true, username: true } },
            },
        });

        if (!log) {
            throw new NotFoundException(`Data monitoring dengan ID ${id} tidak ditemukan.`);
        }

        return log;
    }

    async findLatestByPond(pondId: string) {
        const pond = await this.prisma.pond.findUnique({ where: { id: pondId } });
        if (!pond) {
            throw new NotFoundException(`Kolam dengan ID ${pondId} tidak ditemukan.`);
        }

        return this.prisma.monitoringLog.findFirst({
            where: { pondId },
            orderBy: { recordedAt: 'desc' },
            include: {
                pond: { select: { id: true, code: true, name: true } },
                period: { select: { id: true, periodNumber: true, status: true } },
                officer: { select: { id: true, fullName: true, username: true } },
            },
        });
    }
}