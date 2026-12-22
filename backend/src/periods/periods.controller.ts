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
import { ApiBearerAuth, ApiQuery, ApiTags } from '@nestjs/swagger';
import {
  PeriodRequestStatus,
  PeriodStatus,
  UserRole,
} from '@prisma/client';
import {
  AuthUserPayload,
  CurrentUser,
} from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { CreatePeriodRequestDto } from './dto/create-period-request.dto';
import { CreatePeriodDto } from './dto/create-period.dto';
import { UpdatePeriodStatusDto } from './dto/update-period-status.dto';
import { PeriodsService } from './periods.service';

@ApiTags('Periods')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('periods')
export class PeriodsController {
  constructor(private readonly periodsService: PeriodsService) {}

  @Get()
  @ApiQuery({ name: 'pondId', required: false, type: String })
  @ApiQuery({ name: 'status', required: false, enum: PeriodStatus })
  findAll(
    @Query('pondId') pondId?: string,
    @Query('status') status?: PeriodStatus,
  ) {
    return this.periodsService.findAll({ pondId, status });
  }

  @Get('requests')
  @ApiQuery({ name: 'pondId', required: false, type: String })
  @ApiQuery({ name: 'status', required: false, enum: PeriodRequestStatus })
  findAllRequests(
    @Query('pondId') pondId?: string,
    @Query('status') status?: PeriodRequestStatus,
  ) {
    return this.periodsService.findAllRequests({ pondId, status });
  }

  @Post('requests')
  createRequest(
    @Body() dto: CreatePeriodRequestDto,
    @CurrentUser() user: AuthUserPayload,
  ) {
    return this.periodsService.createRequest(dto, user);
  }

  @Patch('requests/:id/approve')
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  approveRequest(
    @Param('id') id: string,
    @CurrentUser() user: AuthUserPayload,
  ) {
    return this.periodsService.approveRequest(id, user);
  }

  @Patch('requests/:id/reject')
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  rejectRequest(@Param('id') id: string, @CurrentUser() user: AuthUserPayload) {
    return this.periodsService.rejectRequest(id, user);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.periodsService.findOne(id);
  }

  @Post()
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  create(@Body() dto: CreatePeriodDto) {
    return this.periodsService.create(dto);
  }

  @Patch(':id/status')
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  updateStatus(@Param('id') id: string, @Body() dto: UpdatePeriodStatusDto) {
    return this.periodsService.updateStatus(id, dto);
  }
}
