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
import { CreateMonitoringDto } from './dto/create-monitoring.dto';
import { MonitoringQueryDto } from './dto/monitoring-query.dto';
import { MonitoringService } from './monitoring.service';

@ApiTags('Monitoring')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller()
export class MonitoringController {
    constructor(private readonly monitoringService: MonitoringService) { }

    @Post('monitoring')
    @Roles(UserRole.EMPLOYEE, UserRole.MANAGER, UserRole.ADMIN)
    @ApiOperation({ summary: 'Input monitoring harian kolam (officerId dari JWT)' })
    create(
        @Body() dto: CreateMonitoringDto,
        @CurrentUser() user: AuthUserPayload,
    ) {
        return this.monitoringService.create(dto, user.userId);
    }

    @Get('monitoring')
    @Roles(UserRole.ADMIN, UserRole.MANAGER, UserRole.EMPLOYEE)
    @ApiOperation({ summary: 'Riwayat monitoring dengan filter pondId, periodId, date' })
    findAll(@Query() query: MonitoringQueryDto) {
        return this.monitoringService.findAll(query);
    }

    @Get('monitoring/:id')
    @Roles(UserRole.ADMIN, UserRole.MANAGER, UserRole.EMPLOYEE)
    @ApiOperation({ summary: 'Detail satu log monitoring' })
    findOne(@Param('id') id: string) {
        return this.monitoringService.findOne(id);
    }

    @Get('ponds/:pondId/monitoring')
    @Roles(UserRole.ADMIN, UserRole.MANAGER, UserRole.EMPLOYEE)
    @ApiOperation({ summary: 'Riwayat monitoring berdasarkan kolam' })
    findByPond(@Param('pondId') pondId: string) {
        return this.monitoringService.findAll({ pondId });
    }

    @Get('ponds/:pondId/monitoring/latest')
    @Roles(UserRole.ADMIN, UserRole.MANAGER, UserRole.EMPLOYEE)
    @ApiOperation({ summary: 'Monitoring terbaru berdasarkan kolam' })
    findLatestByPond(@Param('pondId') pondId: string) {
        return this.monitoringService.findLatestByPond(pondId);
    }
}