import { ApiPropertyOptional } from '@nestjs/swagger';
import { PondHealthStatus, PondOperationalStatus } from '@prisma/client';
import {
  IsEnum,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsPositive,
  IsString,
} from 'class-validator';

export class UpdatePondDto {
  @ApiPropertyOptional({ example: 'KLM-01' })
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  code?: string;

  @ApiPropertyOptional({ example: 'Kolam Terpal A1' })
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  name?: string;

  @ApiPropertyOptional({ example: 'Terpal Bulat D4' })
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  type?: string;

  @ApiPropertyOptional({ example: 'Blok Utara' })
  @IsOptional()
  @IsString()
  location?: string;

  @ApiPropertyOptional({ example: 550 })
  @IsOptional()
  @IsNumber()
  @IsPositive()
  maxCapacityKg?: number;

  @ApiPropertyOptional({ enum: PondOperationalStatus })
  @IsOptional()
  @IsEnum(PondOperationalStatus)
  operationalStatus?: PondOperationalStatus;

  @ApiPropertyOptional({ enum: PondHealthStatus })
  @IsOptional()
  @IsEnum(PondHealthStatus)
  healthStatus?: PondHealthStatus;
}
