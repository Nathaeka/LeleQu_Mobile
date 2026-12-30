import {
  Controller,
  Get,
  ParseIntPipe,
  Query,
  Res,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiQuery, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { Response } from 'express';
import { Roles } from '../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { MonthlyRecapExcelService } from './monthly-recap-excel.service';
import { ReportsService } from './reports.service';

@ApiTags('Reports (Admin)')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.ADMIN, UserRole.MANAGER)
@Controller('reports')
export class ReportsController {
  constructor(
    private readonly reportsService: ReportsService,
    private readonly monthlyRecapExcelService: MonthlyRecapExcelService,
  ) {}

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

  @Get('monthly-recap/export')
  @Roles(UserRole.ADMIN)
  @ApiQuery({ name: 'year', required: true, type: Number })
  @ApiQuery({ name: 'month', required: true, type: Number })
  async exportMonthlyRecap(
    @Query('year', ParseIntPipe) year: number,
    @Query('month', ParseIntPipe) month: number,
    @Res() res: Response,
  ) {
    const { buffer, filename } =
      await this.monthlyRecapExcelService.generateMonthlyRecap(year, month);

    res.setHeader(
      'Content-Type',
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
    res.setHeader('Content-Disposition', `attachment; filename="${filename}"`);
    res.send(buffer);
  }
}
