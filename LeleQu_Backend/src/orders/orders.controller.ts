import {
  Body,
  Controller,
  Get,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiParam,
  ApiResponse,
  ApiTags,
} from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import {
  AuthUserPayload,
  CurrentUser,
} from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { CreateOrderDto } from './dto/create-order.dto';
import { QueryOrdersDto } from './dto/query-orders.dto';
import { UpdateOrderStatusDto } from './dto/update-order-status.dto';
import { OrdersService } from './orders.service';

@ApiTags('Orders')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('orders')
export class OrdersController {
  constructor(private readonly ordersService: OrdersService) {}

  @Post()
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  @ApiOperation({
    summary:
      'Membuat pesanan baru dan memicu notifikasi real-time ke pegawai',
  })
  @ApiResponse({
    status: 201,
    description: 'Pesanan berhasil dibuat dan notifikasi dikirim.',
  })
  @ApiResponse({
    status: 400,
    description: 'Data pesanan tidak valid.',
  })
  create(
    @CurrentUser() actor: AuthUserPayload,
    @Body() dto: CreateOrderDto,
  ) {
    return this.ordersService.createOrder(actor, dto);
  }

  @Get()
  @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({
    summary:
      'Melihat daftar pesanan masuk dengan filter status, pencarian, dan pagination',
  })
  @ApiResponse({
    status: 200,
    description: 'Daftar pesanan berhasil diambil.',
  })
  findAll(
    @CurrentUser() user: AuthUserPayload,
    @Query() query: QueryOrdersDto,
  ) {
    return this.ordersService.findAll(user, query);
  }

  @Get(':id')
  @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({
    summary: 'Melihat detail pesanan beserta daftar produk dan riwayat status',
  })
  @ApiParam({ name: 'id', description: 'ID pesanan' })
  @ApiResponse({ status: 200, description: 'Detail pesanan.' })
  @ApiResponse({ status: 403, description: 'Tidak berhak mengakses pesanan.' })
  @ApiResponse({ status: 404, description: 'Pesanan tidak ditemukan.' })
  findOne(@CurrentUser() user: AuthUserPayload, @Param('id') id: string) {
    return this.ordersService.findOne(user, id);
  }

  @Patch(':id/status')
  @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({
    summary:
      'Memperbarui status pesanan (MENUNGGU -> DIPROSES -> SELESAI) dan mencatat riwayat',
  })
  @ApiParam({ name: 'id', description: 'ID pesanan' })
  @ApiResponse({
    status: 200,
    description: 'Status pesanan berhasil diperbarui.',
  })
  @ApiResponse({
    status: 400,
    description: 'Transisi status tidak valid.',
  })
  @ApiResponse({
    status: 403,
    description: 'Pegawai tidak berwenang mengubah pesanan ini.',
  })
  @ApiResponse({ status: 404, description: 'Pesanan tidak ditemukan.' })
  updateStatus(
    @CurrentUser() user: AuthUserPayload,
    @Param('id') id: string,
    @Body() dto: UpdateOrderStatusDto,
  ) {
    return this.ordersService.updateStatus(user, id, dto);
  }
}
