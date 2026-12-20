import { Module } from '@nestjs/common';
import { NotificationsModule } from '../notifications/notifications.module';
import { HarvestController } from './harvest.controller';
import { HarvestService } from './harvest.service';

@Module({
  imports: [NotificationsModule],
  controllers: [HarvestController],
  providers: [HarvestService],
  exports: [HarvestService],
})
export class HarvestModule {}
