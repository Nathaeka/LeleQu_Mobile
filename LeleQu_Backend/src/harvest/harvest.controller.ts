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
import {
  ApiBearerAuth,
  ApiOperation,
  ApiParam,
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
import { CreateHarvestRequestDto } from './dto/create-harvest-request.dto';
import { CreatePartialHarvestDto } from './dto/create-partial-harvest.dto';
import { ProcessHarvestRequestDto } from './dto/process-harvest-request.dto';
import { QueryHarvestDto } from './dto/query-harvest.dto';
import { HarvestService } from './harvest.service';

@ApiTags('Harvest')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('harvest')
export class HarvestController {
  constructor(private readonly harvestService: HarvestService) {}

  @Post()
  @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({
    summary: 'Mencatat panen sebagian (periode budidaya tetap aktif)',
  })
  @ApiResponse({
    status: 201,
    description: 'Panen sebagian berhasil dicatat.',
  })
  @ApiResponse({
    status: 400,
    description: 'Validasi gagal atau tidak ada periode aktif.',
  })
  @ApiResponse({
    status: 403,
    description: 'Pegawai tidak memiliki kewenangan atas kolam ini.',
  })
  createPartial(
    @CurrentUser() user: AuthUserPayload,
    @Body() dto: CreatePartialHarvestDto,
  ) {
    return this.harvestService.createPartialHarvest(user, dto);
  }

  @Get()
  @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({ summary: 'Melihat riwayat panen sesuai kewenangan pegawai' })
  @ApiResponse({
    status: 200,
    description: 'Daftar riwayat panen berhasil diambil.',
  })
  findAll(
    @CurrentUser() user: AuthUserPayload,
    @Query() query: QueryHarvestDto,
  ) {
    return this.harvestService.findAllHarvests(user, query);
  }

  @Post('request')
  @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({
    summary:
      'Mengajukan panen seluruhnya (status awal Menunggu Konfirmasi Manager)',
  })
  @ApiResponse({
    status: 201,
    description:
      'Pengajuan panen seluruhnya berhasil dibuat tanpa menutup periode.',
  })
  @ApiResponse({
    status: 409,
    description: 'Sudah ada pengajuan panen seluruhnya yang masih menunggu.',
  })
  createRequest(
    @CurrentUser() user: AuthUserPayload,
    @Body() dto: CreateHarvestRequestDto,
  ) {
    return this.harvestService.createFullHarvestRequest(user, dto);
  }

  @Get('request')
  @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({ summary: 'Melihat daftar pengajuan panen seluruhnya' })
  @ApiResponse({
    status: 200,
    description: 'Daftar pengajuan panen seluruhnya berhasil diambil.',
  })
  findAllRequests(
    @CurrentUser() user: AuthUserPayload,
    @Query() query: QueryHarvestDto,
  ) {
    return this.harvestService.findAllRequests(user, query);
  }

  @Get('request/:id')
  @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({ summary: 'Melihat detail pengajuan panen seluruhnya' })
  @ApiParam({ name: 'id', description: 'ID pengajuan panen' })
  @ApiResponse({ status: 200, description: 'Detail pengajuan panen.' })
  @ApiResponse({ status: 404, description: 'Pengajuan tidak ditemukan.' })
  findOneRequest(
    @CurrentUser() user: AuthUserPayload,
    @Param('id') id: string,
  ) {
    return this.harvestService.findOneRequest(user, id);
  }

  @Patch('request/:id/process')
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  @ApiOperation({
    summary:
      'Memproses (menyetujui/menolak) pengajuan panen seluruhnya (Admin/Manager)',
  })
  @ApiParam({ name: 'id', description: 'ID pengajuan panen' })
  @ApiResponse({
    status: 200,
    description: 'Pengajuan panen berhasil diproses.',
  })
  @ApiResponse({
    status: 403,
    description: 'Hanya Admin atau Manager yang berhak memproses pengajuan.',
  })
  processRequest(
    @CurrentUser() actor: AuthUserPayload,
    @Param('id') id: string,
    @Body() dto: ProcessHarvestRequestDto,
  ) {
    return this.harvestService.processHarvestRequest(actor, id, dto);
  }

  @Get(':id')
  @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
  @ApiOperation({ summary: 'Melihat detail satu data panen' })
  @ApiParam({ name: 'id', description: 'ID panen' })
  @ApiResponse({ status: 200, description: 'Detail data panen.' })
  @ApiResponse({ status: 404, description: 'Data panen tidak ditemukan.' })
  findOne(@CurrentUser() user: AuthUserPayload, @Param('id') id: string) {
    return this.harvestService.findOneHarvest(user, id);
  }
}
