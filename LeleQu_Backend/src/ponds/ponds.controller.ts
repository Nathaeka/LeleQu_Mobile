import {
    Body,
    Controller,
    Get,
    Param,
    Post,
    Query,
    UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import {
    AuthUserPayload,
    CurrentUser,
} from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { CreatePondDto } from './dto/create-pond.dto';
import { PondQueryDto } from './dto/pond-query.dto';
import { PondsService } from './ponds.service';

@ApiTags('Ponds')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('ponds')
export class PondsController {
    constructor(private readonly pondsService: PondsService) { }

    @Get()
    @Roles(UserRole.ADMIN, UserRole.MANAGER, UserRole.EMPLOYEE)
    @ApiOperation({ summary: 'Daftar kolam beserta periode aktif & monitoring terbaru' })
    findAll(@Query() query: PondQueryDto) {
        return this.pondsService.findAll(query);
    }

    @Get(':id')
    @Roles(UserRole.ADMIN, UserRole.MANAGER, UserRole.EMPLOYEE)
    @ApiOperation({ summary: 'Detail kolam beserta riwayat periode dan monitoring terbaru' })
    findOne(@Param('id') id: string) {
        return this.pondsService.findOne(id);
    }

    @Post()
    @Roles(UserRole.ADMIN, UserRole.MANAGER, UserRole.EMPLOYEE)
    @ApiOperation({ summary: 'Tambah kolam baru' })
    create(
        @Body() dto: CreatePondDto,
        @CurrentUser() user: AuthUserPayload,
    ) {
        return this.pondsService.create(dto, user.userId);
    }
}