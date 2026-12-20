import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { PondHealthStatus } from '@prisma/client';
import {
    IsBoolean,
    IsDateString,
    IsEnum,
    IsInt,
    IsNotEmpty,
    IsNumber,
    IsOptional,
    IsString,
    Max,
    Min,
} from 'class-validator';

export class CreateMonitoringDto {
    @ApiProperty({ example: 'clx123pondid' })
    @IsString()
    @IsNotEmpty()
    pondId: string;

    @ApiPropertyOptional({ example: 'clx456periodid' })
    @IsOptional()
    @IsString()
    periodId?: string;

    @ApiPropertyOptional({ example: '2026-12-20T09:00:00.000Z' })
    @IsOptional()
    @IsDateString()
    recordedAt?: string;

    @ApiProperty({ example: 27.5 })
    @IsNumber()
    waterTempC: number;

    @ApiProperty({ example: 7.2, minimum: 0, maximum: 14 })
    @IsNumber()
    @Min(0)
    @Max(14)
    waterPh: number;

    @ApiProperty({ example: 'Jernih kehijauan' })
    @IsString()
    @IsNotEmpty()
    waterCondition: string;

    @ApiPropertyOptional({ example: 'Bersih' })
    @IsOptional()
    @IsString()
    waterCleanliness?: string;

    @ApiProperty({ example: 'Aktif berenang' })
    @IsString()
    @IsNotEmpty()
    fishActivity: string;

    @ApiProperty({ example: 'Lahap' })
    @IsString()
    @IsNotEmpty()
    fishAppetite: string;

    @ApiPropertyOptional({ example: 'Cepat' })
    @IsOptional()
    @IsString()
    feedResponse?: string;

    @ApiPropertyOptional({ example: 'Mulus tanpa luka' })
    @IsOptional()
    @IsString()
    physicalCondition?: string;

    @ApiPropertyOptional({ example: 'Tidak ada' })
    @IsOptional()
    @IsString()
    symptoms?: string;

    @ApiPropertyOptional({ example: 'Tidak ada' })
    @IsOptional()
    @IsString()
    suspectedIssue?: string;

    @ApiPropertyOptional({ example: true, default: false })
    @IsOptional()
    @IsBoolean()
    feedGiven?: boolean;

    @ApiPropertyOptional({ example: 2.5, default: 0 })
    @IsOptional()
    @IsNumber()
    @Min(0)
    feedAmountKg?: number;

    @ApiPropertyOptional({ example: 'Pagi (08:00)' })
    @IsOptional()
    @IsString()
    feedTimeLabel?: string;

    @ApiPropertyOptional({ example: 0, default: 0 })
    @IsOptional()
    @IsInt()
    @Min(0)
    mortalityCount?: number;

    @ApiProperty({ enum: PondHealthStatus, example: PondHealthStatus.NORMAL })
    @IsEnum(PondHealthStatus)
    resultStatus: PondHealthStatus;

    @ApiPropertyOptional({ example: 'Kondisi air stabil setelah hujan ringan' })
    @IsOptional()
    @IsString()
    notes?: string;
}