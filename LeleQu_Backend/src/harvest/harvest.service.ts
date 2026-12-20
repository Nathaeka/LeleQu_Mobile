import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import {
  HarvestConfirmationStatus,
  HarvestType,
  PeriodStatus,
  PondOperationalStatus,
  Prisma,
  StockMutationType,
  UserRole,
} from '@prisma/client';
import { AuthUserPayload } from '../common/decorators/current-user.decorator';
import { NotificationsService } from '../notifications/notifications.service';
import { PrismaService } from '../prisma/prisma.service';
import { CreateHarvestRequestDto } from './dto/create-harvest-request.dto';
import { CreatePartialHarvestDto } from './dto/create-partial-harvest.dto';
import {
  HarvestRequestDecision,
  ProcessHarvestRequestDto,
} from './dto/process-harvest-request.dto';
import { QueryHarvestDto } from './dto/query-harvest.dto';

const HARVEST_INCLUDE = {
  pond: {
    select: {
      id: true,
      code: true,
      name: true,
      operationalStatus: true,
      healthStatus: true,
    },
  },
  period: {
    select: {
      id: true,
      periodNumber: true,
      status: true,
      startDate: true,
      endDate: true,
      initialSeedCount: true,
      estimatedFishCount: true,
      estimatedWeightKg: true,
      totalHarvestedWeightKg: true,
    },
  },
  officer: {
    select: {
      id: true,
      username: true,
      fullName: true,
      jobTitle: true,
      role: true,
    },
  },
  confirmedBy: {
    select: {
      id: true,
      username: true,
      fullName: true,
      role: true,
    },
  },
} satisfies Prisma.HarvestInclude;

@Injectable()
export class HarvestService {
  private readonly logger = new Logger(HarvestService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
  ) {}

  private mapStatusLabel(status: HarvestConfirmationStatus): string {
    switch (status) {
      case HarvestConfirmationStatus.PENDING_CONFIRMATION:
        return 'Menunggu';
      case HarvestConfirmationStatus.CONFIRMED:
        return 'Disetujui';
      case HarvestConfirmationStatus.REJECTED:
        return 'Ditolak';
    }
  }

  private mapTypeLabel(type: HarvestType): string {
    return type === HarvestType.PARTIAL
      ? 'Panen Sebagian'
      : 'Panen Seluruhnya';
  }

  private formatHarvest<
    T extends {
      harvestType: HarvestType;
      confirmationStatus: HarvestConfirmationStatus;
    },
  >(record: T) {
    return {
      ...record,
      harvestTypeLabel: this.mapTypeLabel(record.harvestType),
      confirmationStatusLabel: this.mapStatusLabel(record.confirmationStatus),
    };
  }

  private async getAssignedPondIds(userId: string): Promise<string[]> {
    const assignments = await this.prisma.pondAssignment.findMany({
      where: { userId },
      select: { pondId: true },
    });
    return assignments.map((item) => item.pondId);
  }

  private async assertPondAccess(user: AuthUserPayload, pondId: string) {
    const pond = await this.prisma.pond.findUnique({ where: { id: pondId } });
    if (!pond) {
      throw new NotFoundException('Kolam tidak ditemukan.');
    }

    if (user.role === UserRole.EMPLOYEE) {
      const assignment = await this.prisma.pondAssignment.findUnique({
        where: {
          userId_pondId: {
            userId: user.userId,
            pondId,
          },
        },
      });
      if (!assignment) {
        throw new ForbiddenException(
          'Anda tidak memiliki kewenangan pada kolam ini.',
        );
      }
    }

    return pond;
  }

  private async resolveActivePeriod(pondId: string, periodId?: string) {
    if (periodId) {
      const period = await this.prisma.cultivationPeriod.findUnique({
        where: { id: periodId },
      });
      if (!period || period.pondId !== pondId) {
        throw new NotFoundException(
          'Periode budidaya tidak ditemukan pada kolam tersebut.',
        );
      }
      if (period.status === PeriodStatus.SELESAI) {
        throw new BadRequestException(
          'Periode budidaya ini sudah selesai dan tidak dapat dipanen lagi.',
        );
      }
      return period;
    }

    const activePeriod = await this.prisma.cultivationPeriod.findFirst({
      where: {
        pondId,
        status: { not: PeriodStatus.SELESAI },
      },
      orderBy: { periodNumber: 'desc' },
    });

    if (!activePeriod) {
      throw new BadRequestException(
        'Kolam ini tidak memiliki periode budidaya aktif.',
      );
    }

    return activePeriod;
  }

  private async buildAccessWhere(
    user: AuthUserPayload,
    baseWhere: Prisma.HarvestWhereInput,
  ): Promise<Prisma.HarvestWhereInput> {
    if (user.role !== UserRole.EMPLOYEE) {
      return baseWhere;
    }

    const assignedPondIds = await this.getAssignedPondIds(user.userId);
    return {
      ...baseWhere,
      OR: [
        { officerId: user.userId },
        ...(assignedPondIds.length > 0
          ? [{ pondId: { in: assignedPondIds } }]
          : []),
      ],
    };
  }

  private async assertHarvestReadAccess(
    user: AuthUserPayload,
    harvest: { officerId: string; pondId: string },
  ) {
    if (user.role !== UserRole.EMPLOYEE) return;
    if (harvest.officerId === user.userId) return;

    const assignedPondIds = await this.getAssignedPondIds(user.userId);
    if (!assignedPondIds.includes(harvest.pondId)) {
      throw new ForbiddenException(
        'Anda tidak berhak mengakses data panen ini.',
      );
    }
  }

  async createPartialHarvest(
    user: AuthUserPayload,
    dto: CreatePartialHarvestDto,
  ) {
    const pond = await this.assertPondAccess(user, dto.pondId);
    const period = await this.resolveActivePeriod(pond.id, dto.periodId);

    const fishCount = dto.fishCount ?? 0;
    const harvestDate = dto.harvestDate ? new Date(dto.harvestDate) : new Date();
    const now = new Date();

    const created = await this.prisma.$transaction(async (tx) => {
      const harvest = await tx.harvest.create({
        data: {
          pondId: pond.id,
          periodId: period.id,
          officerId: user.userId,
          harvestType: HarvestType.PARTIAL,
          commodityType: dto.commodityType?.trim() || 'Lele Konsumsi',
          weightKg: dto.weightKg,
          fishCount,
          notes: dto.notes,
          confirmationStatus: HarvestConfirmationStatus.CONFIRMED,
          confirmedById: user.userId,
          confirmedAt: now,
          harvestDate,
        },
        include: HARVEST_INCLUDE,
      });

      const nextEstimatedWeight = Math.max(
        0,
        Number((period.estimatedWeightKg - dto.weightKg).toFixed(2)),
      );
      const nextEstimatedFishCount = Math.max(
        0,
        period.estimatedFishCount - fishCount,
      );

      await tx.cultivationPeriod.update({
        where: { id: period.id },
        data: {
          totalHarvestedWeightKg: Number(
            (period.totalHarvestedWeightKg + dto.weightKg).toFixed(2),
          ),
          estimatedWeightKg: nextEstimatedWeight,
          estimatedFishCount: nextEstimatedFishCount,
        },
      });

      await tx.stockMutation.create({
        data: {
          type: StockMutationType.IN,
          title: `Panen Sebagian ${pond.name}`,
          weightKg: dto.weightKg,
          createdById: user.userId,
        },
      });

      return tx.harvest.findUniqueOrThrow({
        where: { id: harvest.id },
        include: HARVEST_INCLUDE,
      });
    });

    this.logger.log(
      `Panen sebagian dicatat oleh ${user.username} pada ${pond.code}: ${dto.weightKg} kg`,
    );

    return {
      message: 'Pencatatan panen sebagian berhasil disimpan.',
      data: this.formatHarvest(created),
    };
  }

  async findAllHarvests(user: AuthUserPayload, query: QueryHarvestDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const skip = (page - 1) * limit;

    const baseWhere: Prisma.HarvestWhereInput = {
      ...(query.pondId ? { pondId: query.pondId } : {}),
      ...(query.harvestType ? { harvestType: query.harvestType } : {}),
      ...(query.confirmationStatus
        ? { confirmationStatus: query.confirmationStatus }
        : {}),
    };

    const where = await this.buildAccessWhere(user, baseWhere);

    const [items, total] = await Promise.all([
      this.prisma.harvest.findMany({
        where,
        include: HARVEST_INCLUDE,
        orderBy: [{ harvestDate: 'desc' }, { createdAt: 'desc' }],
        skip,
        take: limit,
      }),
      this.prisma.harvest.count({ where }),
    ]);

    return {
      data: items.map((item) => this.formatHarvest(item)),
      meta: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async findOneHarvest(user: AuthUserPayload, id: string) {
    const harvest = await this.prisma.harvest.findUnique({
      where: { id },
      include: HARVEST_INCLUDE,
    });

    if (!harvest) {
      throw new NotFoundException('Data panen tidak ditemukan.');
    }

    await this.assertHarvestReadAccess(user, harvest);

    return this.formatHarvest(harvest);
  }

  async createFullHarvestRequest(
    user: AuthUserPayload,
    dto: CreateHarvestRequestDto,
  ) {
    const pond = await this.assertPondAccess(user, dto.pondId);
    const period = await this.resolveActivePeriod(pond.id, dto.periodId);

    const existingPending = await this.prisma.harvest.findFirst({
      where: {
        pondId: pond.id,
        periodId: period.id,
        harvestType: HarvestType.FULL,
        confirmationStatus: HarvestConfirmationStatus.PENDING_CONFIRMATION,
      },
    });

    if (existingPending) {
      throw new ConflictException(
        'Sudah ada pengajuan panen seluruhnya yang masih menunggu konfirmasi untuk periode kolam ini.',
      );
    }

    const harvestDate = dto.harvestDate ? new Date(dto.harvestDate) : new Date();

    const created = await this.prisma.harvest.create({
      data: {
        pondId: pond.id,
        periodId: period.id,
        officerId: user.userId,
        harvestType: HarvestType.FULL,
        commodityType: dto.commodityType?.trim() || 'Lele Konsumsi',
        weightKg: dto.weightKg,
        fishCount: dto.fishCount ?? 0,
        notes: dto.notes,
        confirmationStatus: HarvestConfirmationStatus.PENDING_CONFIRMATION,
        harvestDate,
      },
      include: HARVEST_INCLUDE,
    });

    await this.notificationsService.notifyManagersHarvestRequest({
      pondName: pond.name,
      officerName: created.officer.fullName,
      weightKg: dto.weightKg,
      harvestId: created.id,
    });

    this.logger.log(
      `Pengajuan panen seluruhnya dibuat oleh ${user.username} untuk ${pond.code} (status: PENDING_CONFIRMATION)`,
    );

    return {
      message:
        'Pengajuan panen seluruhnya berhasil dikirim dan menunggu konfirmasi manager. Periode budidaya belum resmi berakhir.',
      periodClosed: false,
      data: this.formatHarvest(created),
    };
  }

  async findAllRequests(user: AuthUserPayload, query: QueryHarvestDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const skip = (page - 1) * limit;

    const baseWhere: Prisma.HarvestWhereInput = {
      harvestType: HarvestType.FULL,
      ...(query.pondId ? { pondId: query.pondId } : {}),
      ...(query.confirmationStatus
        ? { confirmationStatus: query.confirmationStatus }
        : {}),
    };

    const where = await this.buildAccessWhere(user, baseWhere);

    const [items, total] = await Promise.all([
      this.prisma.harvest.findMany({
        where,
        include: HARVEST_INCLUDE,
        orderBy: { createdAt: 'desc' },
        skip,
        take: limit,
      }),
      this.prisma.harvest.count({ where }),
    ]);

    return {
      data: items.map((item) => this.formatHarvest(item)),
      meta: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async findOneRequest(user: AuthUserPayload, id: string) {
    const request = await this.prisma.harvest.findUnique({
      where: { id },
      include: HARVEST_INCLUDE,
    });

    if (!request || request.harvestType !== HarvestType.FULL) {
      throw new NotFoundException(
        'Pengajuan panen seluruhnya tidak ditemukan.',
      );
    }

    await this.assertHarvestReadAccess(user, request);

    return this.formatHarvest(request);
  }

  async processHarvestRequest(
    actor: AuthUserPayload,
    id: string,
    dto: ProcessHarvestRequestDto,
  ) {
    const request = await this.prisma.harvest.findUnique({
      where: { id },
      include: HARVEST_INCLUDE,
    });

    if (!request || request.harvestType !== HarvestType.FULL) {
      throw new NotFoundException(
        'Pengajuan panen seluruhnya tidak ditemukan.',
      );
    }

    if (
      request.confirmationStatus !==
      HarvestConfirmationStatus.PENDING_CONFIRMATION
    ) {
      throw new BadRequestException(
        `Pengajuan ini sudah diproses sebelumnya dengan status ${this.mapStatusLabel(request.confirmationStatus)}.`,
      );
    }

    const now = new Date();

    if (dto.action === HarvestRequestDecision.APPROVE) {
      const approved = await this.prisma.$transaction(async (tx) => {
        await tx.harvest.update({
          where: { id: request.id },
          data: {
            confirmationStatus: HarvestConfirmationStatus.CONFIRMED,
            confirmedById: actor.userId,
            confirmedAt: now,
            rejectionReason: null,
          },
        });

        if (request.periodId) {
          await tx.cultivationPeriod.update({
            where: { id: request.periodId },
            data: {
              status: PeriodStatus.SELESAI,
              endDate: now,
              estimatedWeightKg: 0,
              estimatedFishCount: 0,
              totalHarvestedWeightKg: {
                increment: request.weightKg,
              },
            },
          });
        }

        await tx.pond.update({
          where: { id: request.pondId },
          data: {
            operationalStatus: PondOperationalStatus.PASCA_PANEN,
          },
        });

        await tx.stockMutation.create({
          data: {
            type: StockMutationType.IN,
            title: `Panen Seluruhnya ${request.pond.name}`,
            weightKg: request.weightKg,
            createdById: actor.userId,
          },
        });

        return tx.harvest.findUniqueOrThrow({
          where: { id: request.id },
          include: HARVEST_INCLUDE,
        });
      });

      await this.notificationsService.notifyEmployeeHarvestDecision({
        employeeId: request.officerId,
        pondName: request.pond.name,
        approved: true,
        harvestId: request.id,
      });

      this.logger.log(
        `Pengajuan panen ${request.id} disetujui oleh ${actor.username}; periode ${request.periodId ?? '-'} ditutup.`,
      );

      return {
        message:
          'Pengajuan panen seluruhnya disetujui. Periode budidaya resmi ditutup.',
        periodClosed: true,
        data: this.formatHarvest(approved),
      };
    }

    const rejected = await this.prisma.harvest.update({
      where: { id: request.id },
      data: {
        confirmationStatus: HarvestConfirmationStatus.REJECTED,
        confirmedById: actor.userId,
        confirmedAt: now,
        rejectionReason: dto.rejectionReason ?? 'Ditolak oleh manager.',
      },
      include: HARVEST_INCLUDE,
    });

    await this.notificationsService.notifyEmployeeHarvestDecision({
      employeeId: request.officerId,
      pondName: request.pond.name,
      approved: false,
      reason: rejected.rejectionReason,
      harvestId: request.id,
    });

    this.logger.log(
      `Pengajuan panen ${request.id} ditolak oleh ${actor.username}.`,
    );

    return {
      message:
        'Pengajuan panen seluruhnya ditolak. Periode budidaya tetap aktif.',
      periodClosed: false,
      data: this.formatHarvest(rejected),
    };
  }
}
