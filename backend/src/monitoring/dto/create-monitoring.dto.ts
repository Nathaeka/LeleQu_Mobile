import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { PondHealthStatus } from '@prisma/client';
import {
  IsDateString,
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  Min,
} from 'class-validator';

export class CreateMonitoringDto {
  @ApiProperty({ example: 'clx123pondid' })
  @IsString()
  @IsNotEmpty()
  pondId: string;

  @ApiPropertyOptional({
    example: 'clx123periodid',
    description: 'Opsional; otomatis mengaitkan ke periode aktif kolam jika kosong',
  })
  @IsOptional()
  @IsString()
  periodId?: string;

  @ApiProperty({ example: 28.5 })
  @IsNumber()
  waterTempC: number;

  @ApiProperty({ example: 7.2 })
  @IsNumber()
  waterPh: number;

  @ApiProperty({ example: 'Hijau Cerah' })
  @IsString()
  @IsNotEmpty()
  waterCondition: string;

  @ApiProperty({ example: 'Aktif berenang' })
  @IsString()
  @IsNotEmpty()
  fishActivity: string;

  @ApiProperty({ example: 'Lahap' })
  @IsString()
  @IsNotEmpty()
  fishAppetite: string;

  @ApiPropertyOptional({ example: 0, default: 0 })
  @IsOptional()
  @IsInt()
  @Min(0)
  mortalityCount?: number;

  @ApiPropertyOptional({ example: 5.5, default: 0 })
  @IsOptional()
  @IsNumber()
  @Min(0)
  feedAmountKg?: number;

  @ApiPropertyOptional({
    enum: PondHealthStatus,
    default: PondHealthStatus.NORMAL,
  })
  @IsOptional()
  @IsEnum(PondHealthStatus)
  resultStatus?: PondHealthStatus;

  @ApiPropertyOptional({ example: 'Kondisi air stabil, ikan responsif saat diberi pakan' })
  @IsOptional()
  @IsString()
  notes?: string;

  @ApiPropertyOptional({ example: '2026-12-22T07:30:00.000Z' })
  @IsOptional()
  @IsDateString()
  recordedAt?: string;
}
