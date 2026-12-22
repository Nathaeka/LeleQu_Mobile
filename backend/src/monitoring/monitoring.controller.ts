import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiQuery, ApiTags } from '@nestjs/swagger';
import { PondHealthStatus, UserRole } from '@prisma/client';
import {
  AuthUserPayload,
  CurrentUser,
} from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { CreateMonitoringDto } from './dto/create-monitoring.dto';
import { MonitoringService } from './monitoring.service';

@ApiTags('Monitoring')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('monitoring')
export class MonitoringController {
  constructor(private readonly monitoringService: MonitoringService) {}

  @Get()
  @ApiQuery({ name: 'pondId', required: false, type: String })
  @ApiQuery({ name: 'periodId', required: false, type: String })
  @ApiQuery({
    name: 'resultStatus',
    required: false,
    enum: PondHealthStatus,
  })
  findAll(
    @Query('pondId') pondId?: string,
    @Query('periodId') periodId?: string,
    @Query('resultStatus') resultStatus?: PondHealthStatus,
  ) {
    return this.monitoringService.findAll({ pondId, periodId, resultStatus });
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.monitoringService.findOne(id);
  }

  @Post()
  create(
    @Body() dto: CreateMonitoringDto,
    @CurrentUser() user: AuthUserPayload,
  ) {
    return this.monitoringService.create(dto, user);
  }

  @Delete(':id')
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  remove(@Param('id') id: string) {
    return this.monitoringService.remove(id);
  }
}
