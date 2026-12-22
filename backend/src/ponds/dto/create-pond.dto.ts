import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { PondHealthStatus, PondOperationalStatus } from '@prisma/client';
import {
  IsEnum,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsPositive,
  IsString,
} from 'class-validator';

export class CreatePondDto {
  @ApiProperty({ example: 'KLM-01' })
  @IsString()
  @IsNotEmpty()
  code: string;

  @ApiProperty({ example: 'Kolam Terpal A1' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ example: 'Terpal Bulat D4' })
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

  @ApiPropertyOptional({
    enum: PondOperationalStatus,
    default: PondOperationalStatus.PERSIAPAN,
  })
  @IsOptional()
  @IsEnum(PondOperationalStatus)
  operationalStatus?: PondOperationalStatus;

  @ApiPropertyOptional({
    enum: PondHealthStatus,
    default: PondHealthStatus.NORMAL,
  })
  @IsOptional()
  @IsEnum(PondHealthStatus)
  healthStatus?: PondHealthStatus;
}
