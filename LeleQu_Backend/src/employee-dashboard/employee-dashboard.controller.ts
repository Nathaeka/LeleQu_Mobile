import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiQuery,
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
import { EmployeeDashboardService } from './employee-dashboard.service';

@ApiTags('Employee Dashboard')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('employee-dashboard')
export class EmployeeDashboardController {
  constructor(
    private readonly employeeDashboardService: EmployeeDashboardService,
  ) {}

  @Get()
  @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({
    summary:
      'Mengambil seluruh ringkasan dashboard pegawai (panen, pesanan, kolam, aktivitas & notifikasi terbaru)',
  })
  @ApiResponse({
    status: 200,
    description: 'Ringkasan dashboard pegawai berhasil diambil.',
  })
  @ApiResponse({ status: 401, description: 'Token JWT tidak valid.' })
  getDashboard(@CurrentUser() user: AuthUserPayload) {
    return this.employeeDashboardService.getDashboard(user);
  }

  @Get('activity')
  @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({
    summary: 'Mengambil daftar aktivitas terbaru pegawai dari database',
  })
  @ApiQuery({
    name: 'limit',
    required: false,
    type: Number,
    example: 15,
    description: 'Jumlah maksimal aktivitas yang diambil (1-50)',
  })
  @ApiResponse({
    status: 200,
    description: 'Aktivitas terbaru pegawai berhasil diambil.',
  })
  getRecentActivity(
    @CurrentUser() user: AuthUserPayload,
    @Query('limit') limit?: string,
  ) {
    const parsed = limit ? Number(limit) : 15;
    return this.employeeDashboardService.getRecentActivities(
      user,
      Number.isFinite(parsed) ? parsed : 15,
    );
  }
}
