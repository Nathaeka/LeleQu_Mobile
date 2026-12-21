import { ApiPropertyOptional } from '@nestjs/swagger';
import { PondOperationalStatus } from '@prisma/client';
import { IsEnum, IsOptional, IsString } from 'class-validator';

export class PondQueryDto {
    @ApiPropertyOptional({ enum: PondOperationalStatus })
    @IsOptional()
    @IsEnum(PondOperationalStatus)
    operationalStatus?: PondOperationalStatus;

    @ApiPropertyOptional({ description: 'Pencarian berdasarkan nama, kode, atau lokasi kolam' })
    @IsOptional()
    @IsString()
    search?: string;
}