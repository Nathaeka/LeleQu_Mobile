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

export class CreatePeriodDto {
  @ApiProperty({ example: 'clx123pondid' })
  @IsString()
  @IsNotEmpty()
  pondId: string;

  @ApiPropertyOptional({
    example: 1,
    description: 'Opsional; jika kosong otomatis meneruskan nomor periode terakhir + 1',
  })
  @IsOptional()
  @IsInt()
  @Min(1)
  periodNumber?: number;

  @ApiProperty({ example: '2026-12-22T00:00:00.000Z' })
  @IsDateString()
  startDate: string;

  @ApiPropertyOptional({ example: 'Balai Benih Boyolali' })
  @IsOptional()
  @IsString()
  seedSource?: string;

  @ApiProperty({ example: 5000 })
  @IsInt()
  @IsPositive()
  initialSeedCount: number;

  @ApiProperty({ example: 25.5 })
  @IsNumber()
  @IsPositive()
  estimatedWeightKg: number;
}
