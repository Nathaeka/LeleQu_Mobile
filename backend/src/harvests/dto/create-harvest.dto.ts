import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { HarvestType } from '@prisma/client';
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

export class CreateHarvestDto {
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

  @ApiProperty({ enum: HarvestType, example: HarvestType.PARTIAL })
  @IsEnum(HarvestType)
  harvestType: HarvestType;

  @ApiPropertyOptional({ example: 450, default: 0 })
  @IsOptional()
  @IsInt()
  @Min(0)
  fishCount?: number;

  @ApiProperty({ example: 50.5 })
  @IsNumber()
  @IsPositive()
  weightKg: number;

  @ApiPropertyOptional({ example: 'Panen ukuran konsumsi 8-10 ekor/kg' })
  @IsOptional()
  @IsString()
  notes?: string;

  @ApiPropertyOptional({ example: '2026-12-22T07:00:00.000Z' })
  @IsOptional()
  @IsDateString()
  harvestDate?: string;
}
