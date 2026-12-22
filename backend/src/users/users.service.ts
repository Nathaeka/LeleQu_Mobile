import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import * as bcrypt from 'bcryptjs';
import { PrismaService } from '../prisma/prisma.service';
import { CreateUserDto } from './dto/create-user.dto';
import { UpdateUserDto } from './dto/update-user.dto';

const userSelect = {
  id: true,
  username: true,
  fullName: true,
  jobTitle: true,
  phone: true,
  email: true,
  role: true,
  isActive: true,
  createdAt: true,
};

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  findAll() {
    return this.prisma.user.findMany({
      select: userSelect,
      orderBy: { createdAt: 'desc' },
    });
  }

  async findOne(id: string) {
    const user = await this.prisma.user.findUnique({
      where: { id },
      select: userSelect,
    });
    if (!user) {
      throw new NotFoundException(`User dengan id ${id} tidak ditemukan.`);
    }
    return user;
  }

  async create(dto: CreateUserDto) {
    const existing = await this.prisma.user.findUnique({
      where: { username: dto.username.trim() },
    });
    if (existing) {
      throw new ConflictException('Username sudah digunakan.');
    }

    const passwordHash = await bcrypt.hash(dto.password, 10);
    return this.prisma.user.create({
      data: {
        username: dto.username.trim(),
        passwordHash,
        fullName: dto.fullName.trim(),
        jobTitle: dto.jobTitle?.trim(),
        phone: dto.phone?.trim(),
        email: dto.email?.trim(),
        role: dto.role,
      },
      select: userSelect,
    });
  }

  async update(id: string, dto: UpdateUserDto) {
    const existing = await this.prisma.user.findUnique({ where: { id } });
    if (!existing) {
      throw new NotFoundException(`User dengan id ${id} tidak ditemukan.`);
    }

    const normalizedEmail = dto.email?.trim();
    if (normalizedEmail && normalizedEmail !== existing.email) {
      const emailOwner = await this.prisma.user.findUnique({
        where: { email: normalizedEmail },
      });
      if (emailOwner) {
        throw new ConflictException('Email sudah digunakan.');
      }
    }

    const passwordHash = dto.password
      ? await bcrypt.hash(dto.password, 10)
      : undefined;

    return this.prisma.user.update({
      where: { id },
      data: {
        ...(dto.fullName !== undefined
          ? { fullName: dto.fullName.trim() }
          : {}),
        ...(dto.jobTitle !== undefined
          ? { jobTitle: dto.jobTitle.trim() }
          : {}),
        ...(dto.phone !== undefined ? { phone: dto.phone.trim() } : {}),
        ...(normalizedEmail !== undefined ? { email: normalizedEmail } : {}),
        ...(dto.role !== undefined ? { role: dto.role } : {}),
        ...(dto.isActive !== undefined ? { isActive: dto.isActive } : {}),
        ...(passwordHash !== undefined ? { passwordHash } : {}),
      },
      select: userSelect,
    });
  }

  async remove(id: string, requesterId: string) {
    if (id === requesterId) {
      throw new BadRequestException(
        'Anda tidak dapat menghapus akun Anda sendiri.',
      );
    }

    const existing = await this.prisma.user.findUnique({ where: { id } });
    if (!existing) {
      throw new NotFoundException(`User dengan id ${id} tidak ditemukan.`);
    }

    await this.prisma.user.delete({ where: { id } });
    return { message: `User ${existing.username} berhasil dihapus.`, id };
  }
}
