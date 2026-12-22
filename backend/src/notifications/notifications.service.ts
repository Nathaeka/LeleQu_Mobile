import {
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { UserRole } from '@prisma/client';
import { AuthUserPayload } from '../common/decorators/current-user.decorator';
import { PrismaService } from '../prisma/prisma.service';
import { CreateNotificationDto } from './dto/create-notification.dto';

@Injectable()
export class NotificationsService {
  constructor(private readonly prisma: PrismaService) {}

  async findForUser(user: AuthUserPayload, isRead?: boolean) {
    const scopeWhere = {
      OR: [{ userId: user.userId }, { userId: null }],
    };

    const [items, unreadCount] = await Promise.all([
      this.prisma.notification.findMany({
        where: {
          ...scopeWhere,
          ...(isRead !== undefined ? { isRead } : {}),
        },
        orderBy: { createdAt: 'desc' },
        take: 50,
      }),
      this.prisma.notification.count({
        where: {
          ...scopeWhere,
          isRead: false,
        },
      }),
    ]);

    return {
      unreadCount,
      items,
    };
  }

  async create(dto: CreateNotificationDto) {
    if (dto.userId) {
      const user = await this.prisma.user.findUnique({
        where: { id: dto.userId },
      });
      if (!user) {
        throw new NotFoundException(
          `User dengan id ${dto.userId} tidak ditemukan.`,
        );
      }
    }

    return this.prisma.notification.create({
      data: {
        userId: dto.userId,
        title: dto.title.trim(),
        message: dto.message.trim(),
        orderId: dto.orderId,
      },
    });
  }

  async markAsRead(id: string, user: AuthUserPayload) {
    const notification = await this.prisma.notification.findUnique({
      where: { id },
    });
    if (!notification) {
      throw new NotFoundException(
        `Notifikasi dengan id ${id} tidak ditemukan.`,
      );
    }

    const isOwnerOrBroadcast =
      notification.userId === null || notification.userId === user.userId;
    const isPrivileged =
      user.role === UserRole.ADMIN || user.role === UserRole.MANAGER;
    if (!isOwnerOrBroadcast && !isPrivileged) {
      throw new ForbiddenException(
        'Anda tidak memiliki akses ke notifikasi ini.',
      );
    }

    return this.prisma.notification.update({
      where: { id },
      data: { isRead: true },
    });
  }

  async markAllAsRead(user: AuthUserPayload) {
    const result = await this.prisma.notification.updateMany({
      where: {
        OR: [{ userId: user.userId }, { userId: null }],
        isRead: false,
      },
      data: { isRead: true },
    });

    return {
      message: 'Semua notifikasi ditandai sudah dibaca.',
      updatedCount: result.count,
    };
  }

  async remove(id: string) {
    const existing = await this.prisma.notification.findUnique({
      where: { id },
    });
    if (!existing) {
      throw new NotFoundException(
        `Notifikasi dengan id ${id} tidak ditemukan.`,
      );
    }

    await this.prisma.notification.delete({ where: { id } });
    return { message: 'Notifikasi berhasil dihapus.', id };
  }
}
