// Assisted-by: Antigravity:gemini-4-neon (2026-12-17)
import {
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import * as bcrypt from 'bcryptjs';
import { PrismaService } from '../prisma/prisma.service';
import { CreateUserDto } from './dto/create-user.dto';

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
}
