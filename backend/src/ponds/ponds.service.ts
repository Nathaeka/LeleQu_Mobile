import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PondHealthStatus, PondOperationalStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { CreatePondDto } from './dto/create-pond.dto';
import { UpdatePondDto } from './dto/update-pond.dto';

@Injectable()
export class PondsService {
  constructor(private readonly prisma: PrismaService) {}

  findAll(filters?: {
    operationalStatus?: PondOperationalStatus;
    healthStatus?: PondHealthStatus;
  }) {
    return this.prisma.pond.findMany({
      where: {
        ...(filters?.operationalStatus
          ? { operationalStatus: filters.operationalStatus }
          : {}),
        ...(filters?.healthStatus ? { healthStatus: filters.healthStatus } : {}),
      },
      include: {
        periods: {
          orderBy: { periodNumber: 'desc' },
          take: 1,
        },
        _count: {
          select: {
            periods: true,
            periodRequests: true,
            monitoringLogs: true,
            harvests: true,
          },
        },
      },
      orderBy: { code: 'asc' },
    });
  }

  async findOne(id: string) {
    const pond = await this.prisma.pond.findUnique({
      where: { id },
      include: {
        periods: {
          orderBy: { periodNumber: 'desc' },
        },
        periodRequests: {
          orderBy: { createdAt: 'desc' },
          take: 10,
        },
        monitoringLogs: {
          orderBy: { recordedAt: 'desc' },
          take: 10,
          include: {
            officer: {
              select: { id: true, fullName: true, username: true },
            },
          },
        },
        harvests: {
          orderBy: { harvestDate: 'desc' },
          take: 10,
          include: {
            officer: {
              select: { id: true, fullName: true, username: true },
            },
          },
        },
      },
    });

    if (!pond) {
      throw new NotFoundException(`Kolam dengan id ${id} tidak ditemukan.`);
    }

    return pond;
  }

  async create(dto: CreatePondDto) {
    const normalizedCode = dto.code.trim();
    const existing = await this.prisma.pond.findUnique({
      where: { code: normalizedCode },
    });
    if (existing) {
      throw new ConflictException(
        `Kode kolam ${normalizedCode} sudah digunakan.`,
      );
    }

    return this.prisma.pond.create({
      data: {
        code: normalizedCode,
        name: dto.name.trim(),
        type: dto.type.trim(),
        location: dto.location?.trim(),
        maxCapacityKg: dto.maxCapacityKg,
        operationalStatus: dto.operationalStatus,
        healthStatus: dto.healthStatus,
      },
    });
  }

  async update(id: string, dto: UpdatePondDto) {
    const existing = await this.prisma.pond.findUnique({ where: { id } });
    if (!existing) {
      throw new NotFoundException(`Kolam dengan id ${id} tidak ditemukan.`);
    }

    const normalizedCode = dto.code?.trim();
    if (normalizedCode && normalizedCode !== existing.code) {
      const codeOwner = await this.prisma.pond.findUnique({
        where: { code: normalizedCode },
      });
      if (codeOwner) {
        throw new ConflictException(
          `Kode kolam ${normalizedCode} sudah digunakan.`,
        );
      }
    }

    return this.prisma.pond.update({
      where: { id },
      data: {
        ...(normalizedCode !== undefined ? { code: normalizedCode } : {}),
        ...(dto.name !== undefined ? { name: dto.name.trim() } : {}),
        ...(dto.type !== undefined ? { type: dto.type.trim() } : {}),
        ...(dto.location !== undefined
          ? { location: dto.location.trim() }
          : {}),
        ...(dto.maxCapacityKg !== undefined
          ? { maxCapacityKg: dto.maxCapacityKg }
          : {}),
        ...(dto.operationalStatus !== undefined
          ? { operationalStatus: dto.operationalStatus }
          : {}),
        ...(dto.healthStatus !== undefined
          ? { healthStatus: dto.healthStatus }
          : {}),
      },
    });
  }

  async remove(id: string) {
    const existing = await this.prisma.pond.findUnique({ where: { id } });
    if (!existing) {
      throw new NotFoundException(`Kolam dengan id ${id} tidak ditemukan.`);
    }

    await this.prisma.pond.delete({ where: { id } });
    return { message: `Kolam ${existing.name} berhasil dihapus.`, id };
  }
}
