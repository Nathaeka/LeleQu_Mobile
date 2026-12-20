import { ApiPropertyOptional } from '@nestjs/swagger';
import { HarvestConfirmationStatus, HarvestType } from '@prisma/client';
import { Transform, Type } from 'class-transformer';
import { IsEnum, IsInt, IsOptional, IsString, Max, Min } from 'class-validator';

function normalizeConfirmationStatus(value: unknown): unknown {
  if (typeof value !== 'string') return value;
  const upper = value.trim().toUpperCase();
  if (upper === 'MENUNGGU' || upper === 'PENDING') {
    return HarvestConfirmationStatus.PENDING_CONFIRMATION;
  }
  if (upper === 'DISETUJUI' || upper === 'APPROVED') {
    return HarvestConfirmationStatus.CONFIRMED;
  }
  if (upper === 'DITOLAK') {
    return HarvestConfirmationStatus.REJECTED;
  }
  return upper;
}

export class QueryHarvestDto {
  @ApiPropertyOptional({ description: 'Filter berdasarkan ID kolam' })
  @IsOptional()
  @IsString()
  pondId?: string;

  @ApiPropertyOptional({
    enum: HarvestType,
    description: 'Filter tipe panen (PARTIAL / FULL)',
  })
  @IsOptional()
  @IsEnum(HarvestType)
  harvestType?: HarvestType;

  @ApiPropertyOptional({
    enum: HarvestConfirmationStatus,
    description:
      'Filter status konfirmasi (PENDING_CONFIRMATION/MENUNGGU, CONFIRMED/DISETUJUI, REJECTED/DITOLAK)',
  })
  @IsOptional()
  @Transform(({ value }) => normalizeConfirmationStatus(value))
  @IsEnum(HarvestConfirmationStatus)
  confirmationStatus?: HarvestConfirmationStatus;

  @ApiPropertyOptional({ default: 1, minimum: 1 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  page?: number = 1;

  @ApiPropertyOptional({ default: 20, minimum: 1, maximum: 100 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100)
  limit?: number = 20;
}
