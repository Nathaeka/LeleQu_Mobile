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
import { AuthUserPayload } from '../common/decorators/current-user.decorator';
import { PrismaService } from '../prisma/prisma.service';
import { CreatePeriodRequestDto } from './dto/create-period-request.dto';
import { CreatePeriodDto } from './dto/create-period.dto';
import { UpdatePeriodStatusDto } from './dto/update-period-status.dto';

@Injectable()
export class PeriodsService {
  constructor(private readonly prisma: PrismaService) {}

  findAll(filters?: { pondId?: string; status?: PeriodStatus }) {
    return this.prisma.cultivationPeriod.findMany({
      where: {
        ...(filters?.pondId ? { pondId: filters.pondId } : {}),
        ...(filters?.status ? { status: filters.status } : {}),
      },
      include: {
        pond: {
          select: {
            id: true,
            code: true,
            name: true,
            operationalStatus: true,
            healthStatus: true,
          },
        },
        _count: {
          select: {
            monitoringLogs: true,
            harvests: true,
          },
        },
      },
      orderBy: [{ createdAt: 'desc' }],
    });
  }

  async findOne(id: string) {
    const period = await this.prisma.cultivationPeriod.findUnique({
      where: { id },
      include: {
        pond: true,
        monitoringLogs: {
          orderBy: { recordedAt: 'desc' },
          include: {
            officer: {
              select: { id: true, fullName: true, username: true },
            },
          },
        },
        harvests: {
          orderBy: { harvestDate: 'desc' },
          include: {
            officer: {
              select: { id: true, fullName: true, username: true },
            },
          },
        },
      },
    });

    if (!period) {
      throw new NotFoundException(`Periode dengan id ${id} tidak ditemukan.`);
    }

    return period;
  }

  async create(dto: CreatePeriodDto) {
    const pond = await this.prisma.pond.findUnique({
      where: { id: dto.pondId },
    });
    if (!pond) {
      throw new NotFoundException(
        `Kolam dengan id ${dto.pondId} tidak ditemukan.`,
      );
    }

    const activePeriod = await this.prisma.cultivationPeriod.findFirst({
      where: {
        pondId: dto.pondId,
        status: { not: PeriodStatus.SELESAI },
      },
    });
    if (activePeriod) {
      throw new ConflictException(
        `Kolam ${pond.name} masih memiliki periode aktif (Periode #${activePeriod.periodNumber}).`,
      );
    }

    const latestPeriod = await this.prisma.cultivationPeriod.findFirst({
      where: { pondId: dto.pondId },
      orderBy: { periodNumber: 'desc' },
      select: { periodNumber: true },
    });
    const nextPeriodNumber =
      dto.periodNumber ?? (latestPeriod?.periodNumber ?? 0) + 1;

    return this.prisma.$transaction(async (tx) => {
      const period = await tx.cultivationPeriod.create({
        data: {
          pondId: dto.pondId,
          periodNumber: nextPeriodNumber,
          status: PeriodStatus.PEMBESARAN,
          startDate: new Date(dto.startDate),
          seedSource: dto.seedSource?.trim(),
          initialSeedCount: dto.initialSeedCount,
          estimatedFishCount: dto.initialSeedCount,
          estimatedWeightKg: dto.estimatedWeightKg,
        },
        include: { pond: true },
      });

      await tx.pond.update({
        where: { id: dto.pondId },
        data: { operationalStatus: PondOperationalStatus.AKTIF },
      });

      return period;
    });
  }

  async updateStatus(id: string, dto: UpdatePeriodStatusDto) {
    const existing = await this.prisma.cultivationPeriod.findUnique({
      where: { id },
    });
    if (!existing) {
      throw new NotFoundException(`Periode dengan id ${id} tidak ditemukan.`);
    }

    return this.prisma.$transaction(async (tx) => {
      const endDate =
        dto.status === PeriodStatus.SELESAI
          ? dto.endDate
            ? new Date(dto.endDate)
            : new Date()
          : dto.endDate
            ? new Date(dto.endDate)
            : existing.endDate;

      const updated = await tx.cultivationPeriod.update({
        where: { id },
        data: {
          status: dto.status,
          endDate,
        },
        include: { pond: true },
      });

      if (dto.status === PeriodStatus.SELESAI) {
        await tx.pond.update({
          where: { id: existing.pondId },
          data: { operationalStatus: PondOperationalStatus.PASCA_PANEN },
        });
      }

      return updated;
    });
  }

  findAllRequests(filters?: {
    pondId?: string;
    status?: PeriodRequestStatus;
  }) {
    return this.prisma.periodRequest.findMany({
      where: {
        ...(filters?.pondId ? { pondId: filters.pondId } : {}),
        ...(filters?.status ? { status: filters.status } : {}),
      },
      include: {
        pond: {
          select: {
            id: true,
            code: true,
            name: true,
            operationalStatus: true,
          },
        },
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async createRequest(dto: CreatePeriodRequestDto, user: AuthUserPayload) {
    const pond = await this.prisma.pond.findUnique({
      where: { id: dto.pondId },
    });
    if (!pond) {
      throw new NotFoundException(
        `Kolam dengan id ${dto.pondId} tidak ditemukan.`,
      );
    }

    const latestPeriod = await this.prisma.cultivationPeriod.findFirst({
      where: { pondId: dto.pondId },
      orderBy: { periodNumber: 'desc' },
      select: { periodNumber: true },
    });
    const proposedPeriodNumber =
      dto.proposedPeriodNumber ?? (latestPeriod?.periodNumber ?? 0) + 1;

    return this.prisma.periodRequest.create({
      data: {
        pondId: dto.pondId,
        proposedPeriodNumber,
        seedCount: dto.seedCount,
        initialWeightKg: dto.initialWeightKg,
        plannedStockingDate: new Date(dto.plannedStockingDate),
        seedSource: dto.seedSource?.trim(),
        notes: dto.notes?.trim(),
        requestedBy: user.userId,
        status: PeriodRequestStatus.PENDING,
      },
      include: {
        pond: {
          select: { id: true, code: true, name: true },
        },
        requester: {
          select: { id: true, fullName: true, username: true },
        },
      },
    });
  }

  async approveRequest(id: string, user: AuthUserPayload) {
    const request = await this.prisma.periodRequest.findUnique({
      where: { id },
      include: { pond: true },
    });
    if (!request) {
      throw new NotFoundException(
        `Pengajuan periode dengan id ${id} tidak ditemukan.`,
      );
    }
    if (request.status !== PeriodRequestStatus.PENDING) {
      throw new BadRequestException(
        `Pengajuan periode sudah diproses dengan status ${request.status}.`,
      );
    }

    const activePeriod = await this.prisma.cultivationPeriod.findFirst({
      where: {
        pondId: request.pondId,
        status: { not: PeriodStatus.SELESAI },
      },
    });
    if (activePeriod) {
      throw new ConflictException(
        `Kolam ${request.pond.name} masih memiliki periode aktif (Periode #${activePeriod.periodNumber}).`,
      );
    }

    return this.prisma.$transaction(async (tx) => {
      const period = await tx.cultivationPeriod.create({
        data: {
          pondId: request.pondId,
          periodNumber: request.proposedPeriodNumber,
          status: PeriodStatus.PEMBESARAN,
          startDate: request.plannedStockingDate,
          seedSource: request.seedSource,
          initialSeedCount: request.seedCount,
          estimatedFishCount: request.seedCount,
          estimatedWeightKg: request.initialWeightKg,
        },
        include: { pond: true },
      });

      const updatedRequest = await tx.periodRequest.update({
        where: { id },
        data: {
          status: PeriodRequestStatus.APPROVED,
          reviewedBy: user.userId,
          reviewedAt: new Date(),
          createdPeriodId: period.id,
        },
      });

      await tx.pond.update({
        where: { id: request.pondId },
        data: { operationalStatus: PondOperationalStatus.AKTIF },
      });

      return { request: updatedRequest, period };
    });
  }

  async rejectRequest(id: string, user: AuthUserPayload) {
    const request = await this.prisma.periodRequest.findUnique({
      where: { id },
    });
    if (!request) {
      throw new NotFoundException(
        `Pengajuan periode dengan id ${id} tidak ditemukan.`,
      );
    }
    if (request.status !== PeriodRequestStatus.PENDING) {
      throw new BadRequestException(
        `Pengajuan periode sudah diproses dengan status ${request.status}.`,
      );
    }

    return this.prisma.periodRequest.update({
      where: { id },
      data: {
        status: PeriodRequestStatus.REJECTED,
        reviewedBy: user.userId,
        reviewedAt: new Date(),
      },
    });
  }
}
