import {
  Controller,
  Get,
  Param,
  Patch,
  Query,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiParam,
  ApiQuery,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import {
  AuthUserPayload,
  CurrentUser,
} from '../common/decorators/current-user.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { QueryNotificationsDto } from './dto/query-notifications.dto';
import { NotificationsService } from './notifications.service';

@ApiTags('Notifications')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('notifications')
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @Get()
  @ApiOperation({ summary: 'Melihat daftar notifikasi milik pengguna login' })
  @ApiResponse({
    status: 200,
    description: 'Daftar notifikasi berhasil diambil.',
  })
  findAll(
    @CurrentUser() user: AuthUserPayload,
    @Query() query: QueryNotificationsDto,
  ) {
    return this.notificationsService.findAllForUser(user.userId, query);
  }

  @Get('latest')
  @ApiOperation({
    summary:
      'Melihat notifikasi terbaru & data banner kuning pesanan baru (polling fallback)',
  })
  @ApiQuery({ name: 'limit', required: false, type: Number, example: 5 })
  @ApiResponse({
    status: 200,
    description: 'Notifikasi terbaru dan status banner pesanan baru.',
  })
  findLatest(
    @CurrentUser() user: AuthUserPayload,
    @Query('limit') limit?: string,
  ) {
    return this.notificationsService.findLatestForUser(
      user.userId,
      limit ? Number(limit) : 5,
    );
  }

  @Get('unread-count')
  @ApiOperation({ summary: 'Menghitung jumlah notifikasi yang belum dibaca' })
  @ApiResponse({
    status: 200,
    description: 'Jumlah notifikasi belum dibaca.',
    schema: {
      example: { unreadCount: 2, unreadNewOrderCount: 1 },
    },
  })
  getUnreadCount(@CurrentUser() user: AuthUserPayload) {
    return this.notificationsService.getUnreadCount(user.userId);
  }

  @Patch('read-all')
  @ApiOperation({
    summary: 'Menandai seluruh notifikasi pengguna sebagai sudah dibaca',
  })
  @ApiResponse({
    status: 200,
    description: 'Semua notifikasi berhasil ditandai dibaca.',
  })
  markAllAsRead(@CurrentUser() user: AuthUserPayload) {
    return this.notificationsService.markAllAsRead(user.userId);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Mengambil detail satu notifikasi' })
  @ApiParam({ name: 'id', description: 'ID notifikasi' })
  @ApiResponse({ status: 200, description: 'Detail notifikasi.' })
  @ApiResponse({ status: 403, description: 'Bukan pemilik notifikasi.' })
  @ApiResponse({ status: 404, description: 'Notifikasi tidak ditemukan.' })
  findOne(@CurrentUser() user: AuthUserPayload, @Param('id') id: string) {
    return this.notificationsService.findOneForUser(user.userId, id);
  }

  @Patch(':id/read')
  @ApiOperation({ summary: 'Menandai satu notifikasi sebagai sudah dibaca' })
  @ApiParam({ name: 'id', description: 'ID notifikasi' })
  @ApiResponse({
    status: 200,
    description: 'Notifikasi berhasil ditandai sudah dibaca.',
  })
  @ApiResponse({ status: 404, description: 'Notifikasi tidak ditemukan.' })
  markAsRead(@CurrentUser() user: AuthUserPayload, @Param('id') id: string) {
    return this.notificationsService.markAsRead(user.userId, id);
  }
}
