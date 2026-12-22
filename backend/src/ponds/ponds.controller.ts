import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiQuery, ApiTags } from '@nestjs/swagger';
import {
  PondHealthStatus,
  PondOperationalStatus,
  UserRole,
} from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { CreatePondDto } from './dto/create-pond.dto';
import { UpdatePondDto } from './dto/update-pond.dto';
import { PondsService } from './ponds.service';

@ApiTags('Ponds')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('ponds')
export class PondsController {
  constructor(private readonly pondsService: PondsService) {}

  @Get()
  @ApiQuery({
    name: 'operationalStatus',
    required: false,
    enum: PondOperationalStatus,
  })
  @ApiQuery({
    name: 'healthStatus',
    required: false,
    enum: PondHealthStatus,
  })
  findAll(
    @Query('operationalStatus') operationalStatus?: PondOperationalStatus,
    @Query('healthStatus') healthStatus?: PondHealthStatus,
  ) {
    return this.pondsService.findAll({ operationalStatus, healthStatus });
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.pondsService.findOne(id);
  }

  @Post()
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  create(@Body() dto: CreatePondDto) {
    return this.pondsService.create(dto);
  }

  @Patch(':id')
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  update(@Param('id') id: string, @Body() dto: UpdatePondDto) {
    return this.pondsService.update(id, dto);
  }

  @Delete(':id')
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  remove(@Param('id') id: string) {
    return this.pondsService.remove(id);
  }
}
