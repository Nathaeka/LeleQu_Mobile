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

  @ApiPropertyOptional({
    example: 2,
    description: 'Opsional; jika kosong otomatis meneruskan nomor periode terakhir + 1',
  })
  @IsOptional()
  @IsInt()
  @Min(1)
  proposedPeriodNumber?: number;

  @ApiProperty({ example: 4000 })
  @IsInt()
  @IsPositive()
  seedCount: number;

  @ApiProperty({ example: 20 })
  @IsNumber()
  @IsPositive()
  initialWeightKg: number;

  @ApiProperty({ example: '2026-12-25T00:00:00.000Z' })
  @IsDateString()
  plannedStockingDate: string;

  @ApiPropertyOptional({ example: 'Pembenihan Klaten' })
  @IsOptional()
  @IsString()
  seedSource?: string;

  @ApiPropertyOptional({ example: 'Kolam sudah disterilkan dan air siap tebar' })
  @IsOptional()
  @IsString()
  notes?: string;

  @ApiPropertyOptional({
    example: 'Andi Pratama',
    description: 'Opsional; otomatis diisi nama user yang sedang login jika kosong',
  })
  @IsOptional()
  @IsString()
  requestedBy?: string;
}
