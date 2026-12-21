import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { PondOperationalStatus } from '@prisma/client';
import {
    IsDateString,
    IsEnum,
    IsInt,
    IsNotEmpty,
    IsNumber,
    IsOptional,
    IsPositive,
    IsString,
    Min,
} from 'class-validator';

export class CreatePondDto {
    @ApiProperty({ example: 'KLM-01' })
    @IsString()
    @IsNotEmpty()
    code: string;

    @ApiProperty({ example: 'Kolam Bioflok A1' })
    @IsString()
    @IsNotEmpty()
    name: string;

    @ApiProperty({ example: 'Bioflok' })
    @IsString()
    @IsNotEmpty()
    type: string;

    @ApiPropertyOptional({ example: 'Blok Utara' })
    @IsOptional()
    @IsString()
    location?: string;

    @ApiProperty({ example: 500 })
    @IsNumber()
    @IsPositive()
    maxCapacityKg: number;

    @ApiPropertyOptional({ enum: PondOperationalStatus, default: PondOperationalStatus.AKTIF })
    @IsOptional()
    @IsEnum(PondOperationalStatus)
    operationalStatus?: PondOperationalStatus;

    @ApiPropertyOptional({ example: 2000, description: 'Populasi awal jika status kolam AKTIF' })
    @IsOptional()
    @IsInt()
    @Min(0)
    initialPopulation?: number;

    @ApiPropertyOptional({ example: 20.5, description: 'Estimasi berat awal (kg) jika status kolam AKTIF' })
    @IsOptional()
    @IsNumber()
    @Min(0)
    initialWeightKg?: number;

    @ApiPropertyOptional({ example: '2026-12-20T08:00:00.000Z' })
    @IsOptional()
    @IsDateString()
    startDate?: string;

    @ApiPropertyOptional({ example: 'Kolam baru selesai sterilisasi' })
    @IsOptional()
    @IsString()
    notes?: string;
}