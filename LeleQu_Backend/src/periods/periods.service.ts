import {
    BadRequestException,
    ConflictException,
    Injectable,
    NotFoundException,
} from '@nestjs/common';
import {
    PeriodRequestStatus,
    PeriodStatus,
    PondOperationalStatus,
} from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { CreatePeriodRequestDto } from './dto/create-period-request.dto';

@Injectable()
export class PeriodsService {
    constructor(private readonly prisma: PrismaService) { }

    async findByPond(pondId: string) {
        const pond = await this.prisma.pond.findUnique({ where: { id: pondId } });
        if (!pond) {
            throw new NotFoundException(`Kolam dengan ID ${pondId} tidak ditemukan.`);
        }

        return this.prisma.cultivationPeriod.findMany({
            where: { pondId },
            orderBy: { periodNumber: 'desc' },
            include: {
                pond: { select: { id: true, code: true, name: true } },
            },
        });
    }

    async findOne(id: string) {
        const period = await this.prisma.cultivationPeriod.findUnique({
            where: { id },
            include: {
                pond: { select: { id: true, code: true, name: true, operationalStatus: true } },
                monitoringLogs: {
                    orderBy: { recordedAt: 'desc' },
                    take: 10,
                    include: {
                        officer: { select: { id: true, fullName: true, username: true } },
                    },
                },
                harvests: {
                    orderBy: { harvestDate: 'desc' },
                },
            },
        });

        if (!period) {
            throw new NotFoundException(`Periode budidaya dengan ID ${id} tidak ditemukan.`);
        }

        return period;
    }

    async findRequests(pondId?: string, status?: PeriodRequestStatus) {
        return this.prisma.periodRequest.findMany({
            where: {
                ...(pondId ? { pondId } : {}),
                ...(status ? { status } : {}),
            },
            orderBy: { createdAt: 'desc' },
            include: {
                pond: { select: { id: true, code: true, name: true } },
                requester: { select: { id: true, fullName: true, username: true } },
                reviewer: { select: { id: true, fullName: true, username: true } },
            },
        });
    }

    async createRequest(dto: CreatePeriodRequestDto, userId: string) {
        const pond = await this.prisma.pond.findUnique({
            where: { id: dto.pondId },
            include: {
                periods: {
                    orderBy: { periodNumber: 'desc' },
                    take: 1,
                },
            },
        });

        if (!pond) {
            throw new NotFoundException(`Kolam dengan ID ${dto.pondId} tidak ditemukan.`);
        }

        const latestPeriod = pond.periods[0];
        if (
            latestPeriod &&
            (latestPeriod.status === PeriodStatus.PEMBESARAN ||
                latestPeriod.status === PeriodStatus.PANEN)
        ) {
            throw new ConflictException(
                'Kolam masih memiliki periode budidaya yang aktif.',
            );
        }

        if (pond.operationalStatus === PondOperationalStatus.AKTIF && latestPeriod) {
            throw new BadRequestException(
                'Kolam berstatus AKTIF dengan periode berjalan tidak dapat diajukan periode baru.',
            );
        }

        const expectedNextPeriod = latestPeriod ? latestPeriod.periodNumber + 1 : 1;
        if (dto.proposedPeriodNumber !== expectedNextPeriod) {
            throw new BadRequestException(
                `Nomor periode yang diajukan harus ${expectedNextPeriod} sesuai riwayat kolam.`,
            );
        }

        const duplicatePending = await this.prisma.periodRequest.findFirst({
            where: {
                pondId: dto.pondId,
                proposedPeriodNumber: dto.proposedPeriodNumber,
                status: PeriodRequestStatus.PENDING,
            },
        });

        if (duplicatePending) {
            throw new ConflictException(
                `Pengajuan periode ${dto.proposedPeriodNumber} untuk kolam ini sudah ada dan menunggu persetujuan.`,
            );
        }

        return this.prisma.periodRequest.create({
            data: {
                pondId: dto.pondId,
                proposedPeriodNumber: dto.proposedPeriodNumber,
                seedCount: dto.seedCount,
                initialWeightKg: dto.initialWeightKg,
                plannedStockingDate: new Date(dto.plannedStockingDate),
                seedSource: dto.seedSource?.trim() ?? null,
                notes: dto.notes?.trim() ?? null,
                requestedBy: userId,
                status: PeriodRequestStatus.PENDING,
            },
            include: {
                pond: { select: { id: true, code: true, name: true } },
                requester: { select: { id: true, fullName: true, username: true } },
            },
        });
    }
}