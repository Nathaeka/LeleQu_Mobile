import {
    Body,
    Controller,
    Get,
    Param,
    Post,
    Query,
    UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiQuery, ApiTags } from '@nestjs/swagger';
import { PeriodRequestStatus, UserRole } from '@prisma/client';
import {
    AuthUserPayload,
    CurrentUser,
} from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { CreatePeriodRequestDto } from './dto/create-period-request.dto';
import { PeriodsService } from './periods.service';

@ApiTags('Cultivation Periods')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller()
export class PeriodsController {
    constructor(private readonly periodsService: PeriodsService) { }

    @Get('ponds/:pondId/periods')
    @Roles(UserRole.ADMIN, UserRole.MANAGER, UserRole.EMPLOYEE)
    @ApiOperation({ summary: 'Riwayat periode budidaya pada satu kolam' })
    findByPond(@Param('pondId') pondId: string) {
        return this.periodsService.findByPond(pondId);
    }

    @Get('periods/:id')
    @Roles(UserRole.ADMIN, UserRole.MANAGER, UserRole.EMPLOYEE)
    @ApiOperation({ summary: 'Detail satu periode budidaya' })
    findOne(@Param('id') id: string) {
        return this.periodsService.findOne(id);
    }

    @Get('period-requests')
    @Roles(UserRole.ADMIN, UserRole.MANAGER, UserRole.EMPLOYEE)
    @ApiOperation({ summary: 'Daftar pengajuan periode tebar baru' })
    @ApiQuery({ name: 'pondId', required: false })
    @ApiQuery({ name: 'status', required: false, enum: PeriodRequestStatus })
    findRequests(
        @Query('pondId') pondId?: string,
        @Query('status') status?: PeriodRequestStatus,
    ) {
        return this.periodsService.findRequests(pondId, status);
    }

    @Post('period-requests')
    @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
    @ApiOperation({ summary: 'Ajukan periode tebar baru (status awal PENDING)' })
    createRequest(
        @Body() dto: CreatePeriodRequestDto,
        @CurrentUser() user: AuthUserPayload,
    ) {
        return this.periodsService.createRequest(dto, user.userId);
    }
}