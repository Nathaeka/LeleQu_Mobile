import { Module } from '@nestjs/common';
import { NotificationsModule } from '../notifications/notifications.module';
import { EmployeeDashboardController } from './employee-dashboard.controller';
import { EmployeeDashboardService } from './employee-dashboard.service';

@Module({
  imports: [NotificationsModule],
  controllers: [EmployeeDashboardController],
  providers: [EmployeeDashboardService],
  exports: [EmployeeDashboardService],
})
export class EmployeeDashboardModule {}
