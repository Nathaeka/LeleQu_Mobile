import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
    IsDateString,
    IsInt,
    IsNotEmpty,
    IsNumber,
    IsOptional,
    IsPositive,
    IsString,
    Min,
} from 'class-validator';

export class CreatePeriodRequestDto {
    @ApiProperty({ example: 'clx123pondid' })
    @IsString()
    @IsNotEmpty()
    pondId: string;

    @ApiProperty({ example: 2, description: 'Harus mengikuti riwayat periode kolam (+1 dari terakhir)' })
    @IsInt()
    @Min(1)
    proposedPeriodNumber: number;

    @ApiProperty({ example: 3000 })
    @IsInt()
    @IsPositive()
    seedCount: number;

    @ApiProperty({ example: 25.0 })
    @IsNumber()
    @IsPositive()
    initialWeightKg: number;

    @ApiProperty({ example: '2026-12-25T08:00:00.000Z' })
    @IsDateString()
    plannedStockingDate: string;

    @ApiPropertyOptional({ example: 'Balai Benih Purwokerto' })
    @IsOptional()
    @IsString()
    seedSource?: string;

    @ApiPropertyOptional({ example: 'Kolam sudah dikeringkan dan diisi air baru' })
    @IsOptional()
    @IsString()
    notes?: string;
}