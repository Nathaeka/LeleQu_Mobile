// Assisted-by: Antigravity:gemini-4-neon (2026-12-17)
import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiQuery, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { ReportsService } from './reports.service';

@ApiTags('Reports (Admin)')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.ADMIN, UserRole.MANAGER)
@Controller('reports')
export class ReportsController {
  constructor(private readonly reportsService: ReportsService) {}

  @Get('dashboard')
  getDashboard() {
    return this.reportsService.getDashboard();
  }

  @Get('income')
  @ApiQuery({
    name: 'period',
    required: false,
    enum: ['today', 'month', 'all'],
  })
  getIncome(@Query('period') period?: 'today' | 'month' | 'all') {
    return this.reportsService.getIncome(period ?? 'month');
  }

  @Get('history')
  @ApiQuery({
    name: 'category',
    required: false,
    enum: ['all', 'stock', 'sales'],
  })
  getHistory(@Query('category') category?: 'all' | 'stock' | 'sales') {
    return this.reportsService.getHistory(category ?? 'all');
  }
}
