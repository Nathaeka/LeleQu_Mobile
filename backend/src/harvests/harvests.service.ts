import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  HarvestConfirmationStatus,
  HarvestType,
  PeriodStatus,
  PondOperationalStatus,
  StockMutationType,
} from '@prisma/client';
import { AuthUserPayload } from '../common/decorators/current-user.decorator';
import { PrismaService } from '../prisma/prisma.service';
import { CreateHarvestDto } from './dto/create-harvest.dto';

const harvestInclude = {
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
export class HarvestsService {
  constructor(private readonly prisma: PrismaService) {}

  findAll(filters?: {
    pondId?: string;
    periodId?: string;
    confirmationStatus?: HarvestConfirmationStatus;
    harvestType?: HarvestType;
  }) {
    return this.prisma.harvest.findMany({
      where: {
        ...(filters?.pondId ? { pondId: filters.pondId } : {}),
        ...(filters?.periodId ? { periodId: filters.periodId } : {}),
        ...(filters?.confirmationStatus
          ? { confirmationStatus: filters.confirmationStatus }
          : {}),
        ...(filters?.harvestType ? { harvestType: filters.harvestType } : {}),
      },
      include: harvestInclude,
      orderBy: { harvestDate: 'desc' },
    });
  }

  async findOne(id: string) {
    const harvest = await this.prisma.harvest.findUnique({
      where: { id },
      include: harvestInclude,
    });
    if (!harvest) {
      throw new NotFoundException(`Data panen dengan id ${id} tidak ditemukan.`);
    }
    return harvest;
  }

  async create(dto: CreateHarvestDto, user: AuthUserPayload) {
    const pond = await this.prisma.pond.findUnique({
      where: { id: dto.pondId },
    });
    if (!pond) {
      throw new NotFoundException(
        `Kolam dengan id ${dto.pondId} tidak ditemukan.`,
      );
    }

    const resolvedPeriod = dto.periodId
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

    return this.prisma.harvest.create({
      data: {
        pondId: dto.pondId,
        periodId: resolvedPeriod?.id,
        officerId: user.userId,
        harvestType: dto.harvestType,
        fishCount: dto.fishCount ?? 0,
        weightKg: dto.weightKg,
        notes: dto.notes?.trim(),
        confirmationStatus: HarvestConfirmationStatus.PENDING_CONFIRMATION,
        ...(dto.harvestDate ? { harvestDate: new Date(dto.harvestDate) } : {}),
      },
      include: harvestInclude,
    });
  }

  async confirm(id: string, user: AuthUserPayload) {
    const harvest = await this.prisma.harvest.findUnique({
      where: { id },
      include: {
        pond: true,
        period: true,
      },
    });
    if (!harvest) {
      throw new NotFoundException(`Data panen dengan id ${id} tidak ditemukan.`);
    }
    if (
      harvest.confirmationStatus !==
      HarvestConfirmationStatus.PENDING_CONFIRMATION
    ) {
      throw new BadRequestException(
        `Data panen sudah diproses dengan status ${harvest.confirmationStatus}.`,
      );
    }

    return this.prisma.$transaction(async (tx) => {
      const updatedHarvest = await tx.harvest.update({
        where: { id },
        data: { confirmationStatus: HarvestConfirmationStatus.CONFIRMED },
        include: harvestInclude,
      });

      const stockMutation = await tx.stockMutation.create({
        data: {
          type: StockMutationType.IN,
          title: `Hasil Panen ${harvest.pond.name}`,
          weightKg: harvest.weightKg,
          createdById: user.userId,
        },
      });

      if (harvest.period) {
        const nextEstimatedFish = Math.max(
          0,
          harvest.period.estimatedFishCount - harvest.fishCount,
        );

        if (harvest.harvestType === HarvestType.FULL) {
          await tx.cultivationPeriod.update({
            where: { id: harvest.period.id },
            data: {
              totalHarvestedWeightKg: { increment: harvest.weightKg },
              estimatedFishCount: nextEstimatedFish,
              status: PeriodStatus.SELESAI,
              endDate: new Date(),
            },
          });

          await tx.pond.update({
            where: { id: harvest.pondId },
            data: { operationalStatus: PondOperationalStatus.PASCA_PANEN },
          });
        } else {
          await tx.cultivationPeriod.update({
            where: { id: harvest.period.id },
            data: {
              totalHarvestedWeightKg: { increment: harvest.weightKg },
              estimatedFishCount: nextEstimatedFish,
              ...(harvest.period.status === PeriodStatus.PEMBESARAN
                ? { status: PeriodStatus.PANEN }
                : {}),
            },
          });
        }
      }

      return { harvest: updatedHarvest, stockMutation };
    });
  }

  async reject(id: string) {
    const harvest = await this.prisma.harvest.findUnique({ where: { id } });
    if (!harvest) {
      throw new NotFoundException(`Data panen dengan id ${id} tidak ditemukan.`);
    }
    if (
      harvest.confirmationStatus !==
      HarvestConfirmationStatus.PENDING_CONFIRMATION
    ) {
      throw new BadRequestException(
        `Data panen sudah diproses dengan status ${harvest.confirmationStatus}.`,
      );
    }

    return this.prisma.harvest.update({
      where: { id },
      data: { confirmationStatus: HarvestConfirmationStatus.REJECTED },
      include: harvestInclude,
    });
  }
}
