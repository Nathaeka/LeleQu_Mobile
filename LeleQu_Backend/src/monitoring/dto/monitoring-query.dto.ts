import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsDateString, IsOptional, IsString } from 'class-validator';

export class MonitoringQueryDto {
    @ApiPropertyOptional()
    @IsOptional()
    @IsString()
    pondId?: string;

    @ApiPropertyOptional()
    @IsOptional()
    @IsString()
    periodId?: string;

    @ApiPropertyOptional({ example: '2026-12-20', description: 'Filter tanggal (ISO date)' })
    @IsOptional()
    @IsDateString()
    date?: string;
}