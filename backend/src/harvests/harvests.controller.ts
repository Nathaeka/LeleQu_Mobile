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
  HarvestConfirmationStatus,
  HarvestType,
  UserRole,
} from '@prisma/client';
import {
  AuthUserPayload,
  CurrentUser,
} from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { CreateHarvestDto } from './dto/create-harvest.dto';
import { HarvestsService } from './harvests.service';

@ApiTags('Harvests')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('harvests')
export class HarvestsController {
  constructor(private readonly harvestsService: HarvestsService) {}

  @Get()
  @ApiQuery({ name: 'pondId', required: false, type: String })
  @ApiQuery({ name: 'periodId', required: false, type: String })
  @ApiQuery({
    name: 'confirmationStatus',
    required: false,
    enum: HarvestConfirmationStatus,
  })
  @ApiQuery({ name: 'harvestType', required: false, enum: HarvestType })
  findAll(
    @Query('pondId') pondId?: string,
    @Query('periodId') periodId?: string,
    @Query('confirmationStatus')
    confirmationStatus?: HarvestConfirmationStatus,
    @Query('harvestType') harvestType?: HarvestType,
  ) {
    return this.harvestsService.findAll({
      pondId,
      periodId,
      confirmationStatus,
      harvestType,
    });
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.harvestsService.findOne(id);
  }

  @Post()
  create(
    @Body() dto: CreateHarvestDto,
    @CurrentUser() user: AuthUserPayload,
  ) {
    return this.harvestsService.create(dto, user);
  }

  @Patch(':id/confirm')
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  confirm(@Param('id') id: string, @CurrentUser() user: AuthUserPayload) {
    return this.harvestsService.confirm(id, user);
  }

  @Patch(':id/reject')
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  reject(@Param('id') id: string) {
    return this.harvestsService.reject(id);
  }
}
