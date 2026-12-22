import {
    ConflictException,
    Injectable,
    NotFoundException,
} from '@nestjs/common';
import {
    CultivationPeriod,
    PeriodStatus,
    PondOperationalStatus,
    Prisma,
} from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { CreatePondDto } from './dto/create-pond.dto';
import { PondQueryDto } from './dto/pond-query.dto';

@Injectable()
export class PondsService {
    constructor(private readonly prisma: PrismaService) { }

    async findAll(query: PondQueryDto) {
        const where: Prisma.PondWhereInput = {};

        if (query.operationalStatus) {
            where.operationalStatus = query.operationalStatus;
        }

        if (query.search?.trim()) {
            const q = query.search.trim();
            where.OR = [
                { name: { contains: q, mode: 'insensitive' } },
                { code: { contains: q, mode: 'insensitive' } },
                { location: { contains: q, mode: 'insensitive' } },
            ];
        }

        const ponds = await this.prisma.pond.findMany({
            where,
            orderBy: { createdAt: 'desc' },
            include: {
                periods: {
                    where: { status: { in: [PeriodStatus.PEMBESARAN, PeriodStatus.PANEN] } },
                    orderBy: { periodNumber: 'desc' },
                    take: 1,
                },
                monitoringLogs: {
                    orderBy: { recordedAt: 'desc' },
                    take: 1,
                    include: {
                        officer: { select: { id: true, fullName: true, username: true } },
                    },
                },
            },
        });

        return ponds.map((pond) => {
            const activePeriod = pond.periods[0] ?? null;
            const latestMonitoring = pond.monitoringLogs[0] ?? null;
            return {
                id: pond.id,
                code: pond.code,
                name: pond.name,
                type: pond.type,
                location: pond.location,
                maxCapacityKg: pond.maxCapacityKg,
                operationalStatus: pond.operationalStatus,
                healthStatus: pond.healthStatus,
                notes: pond.notes,
                activePeriodId: activePeriod?.id ?? null,
                activePeriod,
                latestMonitoring,
                createdAt: pond.createdAt,
                updatedAt: pond.updatedAt,
            };
        });
    }

    async findOne(id: string) {
        const pond = await this.prisma.pond.findUnique({
            where: { id },
            include: {
                createdBy: { select: { id: true, fullName: true, username: true } },
                periods: {
                    orderBy: { periodNumber: 'desc' },
                },
                monitoringLogs: {
                    orderBy: { recordedAt: 'desc' },
                    take: 1,
                    include: {
                        officer: { select: { id: true, fullName: true, username: true } },
                    },
                },
            },
        });

        if (!pond) {
            throw new NotFoundException(`Kolam dengan ID ${id} tidak ditemukan.`);
        }

        const activePeriod =
            pond.periods.find(
                (p) => p.status === PeriodStatus.PEMBESARAN || p.status === PeriodStatus.PANEN,
            ) ?? null;

        return {
            id: pond.id,
            code: pond.code,
            name: pond.name,
            type: pond.type,
            location: pond.location,
            maxCapacityKg: pond.maxCapacityKg,
            operationalStatus: pond.operationalStatus,
            healthStatus: pond.healthStatus,
            notes: pond.notes,
            createdBy: pond.createdBy,
            activePeriodId: activePeriod?.id ?? null,
            activePeriod,
            latestMonitoring: pond.monitoringLogs[0] ?? null,
            periodHistory: pond.periods,
            createdAt: pond.createdAt,
            updatedAt: pond.updatedAt,
        };
    }

    async create(dto: CreatePondDto, userId: string) {
        const existing = await this.prisma.pond.findUnique({
            where: { code: dto.code.trim().toUpperCase() },
        });

        if (existing) {
            throw new ConflictException(`Kode kolam ${dto.code} sudah digunakan.`);
        }

        const operationalStatus = dto.operationalStatus ?? PondOperationalStatus.AKTIF;

        return this.prisma.$transaction(async (tx) => {
            const pond = await tx.pond.create({
                data: {
                    code: dto.code.trim().toUpperCase(),
                    name: dto.name.trim(),
                    type: dto.type.trim(),
                    location: dto.location?.trim() ?? null,
                    maxCapacityKg: dto.maxCapacityKg,
                    operationalStatus,
                    notes: dto.notes?.trim() ?? null,
                    createdById: userId,
                },
            });

            let activePeriod: CultivationPeriod | null = null;
            if (
                operationalStatus === PondOperationalStatus.AKTIF &&
                dto.initialPopulation !== undefined &&
                dto.initialPopulation > 0
            ) {
                activePeriod = await tx.cultivationPeriod.create({
                    data: {
                        pondId: pond.id,
                        periodNumber: 1,
                        status: PeriodStatus.PEMBESARAN,
                        startDate: dto.startDate ? new Date(dto.startDate) : new Date(),
                        initialSeedCount: dto.initialPopulation,
                        estimatedFishCount: dto.initialPopulation,
                        estimatedWeightKg: dto.initialWeightKg ?? 0,
                    },
                });
            }

            return {
                ...pond,
                activePeriodId: activePeriod?.id ?? null,
                activePeriod,
            };
        });
    }
}