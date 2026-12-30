import { Module } from '@nestjs/common';
import { MonthlyRecapExcelService } from './monthly-recap-excel.service';
import { ReportsController } from './reports.controller';
import { ReportsService } from './reports.service';

@Module({
  controllers: [ReportsController],
  providers: [ReportsService, MonthlyRecapExcelService],
})
export class ReportsModule {}
