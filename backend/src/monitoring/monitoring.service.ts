import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PeriodStatus, PondHealthStatus } from '@prisma/client';
import { AuthUserPayload } from '../common/decorators/current-user.decorator';
import { PrismaService } from '../prisma/prisma.service';
import { CreateMonitoringDto } from './dto/create-monitoring.dto';

const monitoringInclude = {
  pond: {
    select: { id: true, code: true, name: true },
  },
  period: {
    select: { id: true, periodNumber: true, status: true },
  },
  officer: {
    select: { id: true, fullName: true, username: true },
  },
};

@Injectable()
export class MonitoringService {
  constructor(private readonly prisma: PrismaService) {}

  findAll(filters?: {
    pondId?: string;
    periodId?: string;
    resultStatus?: PondHealthStatus;
  }) {
    return this.prisma.monitoringLog.findMany({
      where: {
        ...(filters?.pondId ? { pondId: filters.pondId } : {}),
        ...(filters?.periodId ? { periodId: filters.periodId } : {}),
        ...(filters?.resultStatus ? { resultStatus: filters.resultStatus } : {}),
      },
      include: monitoringInclude,
      orderBy: { recordedAt: 'desc' },
    });
  }

  async findOne(id: string) {
    const log = await this.prisma.monitoringLog.findUnique({
      where: { id },
      include: monitoringInclude,
    });
    if (!log) {
      throw new NotFoundException(
        `Log monitoring dengan id ${id} tidak ditemukan.`,
      );
    }
    return log;
  }

  async create(dto: CreateMonitoringDto, user: AuthUserPayload) {
    const pond = await this.prisma.pond.findUnique({
      where: { id: dto.pondId },
    });
    if (!pond) {
      throw new NotFoundException(
        `Kolam dengan id ${dto.pondId} tidak ditemukan.`,
      );
    }

    let resolvedPeriod = dto.periodId
      ? await this.prisma.cultivationPeriod.findUnique({
          where: { id: dto.periodId },
        })
      : await this.prisma.cultivationPeriod.findFirst({
          where: {
            pondId: dto.pondId,
            status: { not: PeriodStatus.SELESAI },
          },
          orderBy: { periodNumber: 'desc' },
        });

    if (dto.periodId && !resolvedPeriod) {
      throw new NotFoundException(
        `Periode dengan id ${dto.periodId} tidak ditemukan.`,
      );
    }
    if (resolvedPeriod && resolvedPeriod.pondId !== dto.pondId) {
      throw new BadRequestException(
        'Periode yang dipilih tidak sesuai dengan kolam.',
      );
    }

    const mortalityCount = dto.mortalityCount ?? 0;
    const feedAmountKg = dto.feedAmountKg ?? 0;
    const resultStatus = dto.resultStatus ?? PondHealthStatus.NORMAL;

    return this.prisma.$transaction(async (tx) => {
      const log = await tx.monitoringLog.create({
        data: {
          pondId: dto.pondId,
          periodId: resolvedPeriod?.id,
          officerId: user.userId,
          waterTempC: dto.waterTempC,
          waterPh: dto.waterPh,
          waterCondition: dto.waterCondition.trim(),
          fishActivity: dto.fishActivity.trim(),
          fishAppetite: dto.fishAppetite.trim(),
          mortalityCount,
          feedAmountKg,
          resultStatus,
          notes: dto.notes?.trim(),
          ...(dto.recordedAt ? { recordedAt: new Date(dto.recordedAt) } : {}),
        },
        include: monitoringInclude,
      });

      await tx.pond.update({
        where: { id: dto.pondId },
        data: { healthStatus: resultStatus },
      });

      if (resolvedPeriod && mortalityCount > 0) {
        const nextEstimatedFish = Math.max(
          0,
          resolvedPeriod.estimatedFishCount - mortalityCount,
        );
        await tx.cultivationPeriod.update({
          where: { id: resolvedPeriod.id },
          data: {
            totalMortalityCount: { increment: mortalityCount },
            estimatedFishCount: nextEstimatedFish,
          },
        });
      }

      return log;
    });
  }

  async remove(id: string) {
    const existing = await this.prisma.monitoringLog.findUnique({
      where: { id },
    });
    if (!existing) {
      throw new NotFoundException(
        `Log monitoring dengan id ${id} tidak ditemukan.`,
      );
    }

    await this.prisma.monitoringLog.delete({ where: { id } });
    return { message: 'Log monitoring berhasil dihapus.', id };
  }
}
