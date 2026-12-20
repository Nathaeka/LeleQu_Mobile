import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  IsDateString,
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsPositive,
  IsString,
  MaxLength,
  Min,
} from 'class-validator';

export class CreatePartialHarvestDto {
  @ApiProperty({
    description: 'ID kolam yang dipanen',
    example: 'pond-klm-a1',
  })
  @IsString()
  @IsNotEmpty({ message: 'ID kolam wajib diisi.' })
  pondId: string;

  @ApiPropertyOptional({
    description:
      'ID periode budidaya aktif (opsional; otomatis memakai periode aktif kolam jika kosong)',
    example: 'period-klm-a1-1',
  })
  @IsOptional()
  @IsString()
  periodId?: string;

  @ApiPropertyOptional({
    description: 'Jenis komoditas/ukuran lele hasil panen',
    example: 'Lele Konsumsi (8-9 ekor/kg)',
    default: 'Lele Konsumsi',
  })
  @IsOptional()
  @IsString()
  @MaxLength(120)
  commodityType?: string;

  @ApiProperty({
    description: 'Berat hasil panen dalam kilogram (harus lebih dari 0)',
    example: 35.5,
  })
  @Type(() => Number)
  @IsNumber({}, { message: 'Berat panen harus berupa angka.' })
  @IsPositive({ message: 'Jumlah hasil panen (kg) harus lebih dari 0.' })
  weightKg: number;

  @ApiPropertyOptional({
    description: 'Estimasi jumlah ikan yang dipanen (ekor)',
    example: 280,
    default: 0,
  })
  @IsOptional()
  @Type(() => Number)
  @IsInt({ message: 'Jumlah ekor ikan harus bilangan bulat.' })
  @Min(0, { message: 'Jumlah ekor ikan tidak boleh negatif.' })
  fishCount?: number;

  @ApiPropertyOptional({
    description: 'Tanggal panen (ISO 8601). Default waktu saat ini.',
    example: '2026-12-20T08:30:00.000Z',
  })
  @IsOptional()
  @IsDateString({}, { message: 'Format tanggal panen harus ISO 8601.' })
  harvestDate?: string;

  @ApiPropertyOptional({
    description: 'Catatan tambahan hasil panen',
    example: 'Ukuran lele 7-8 ekor/kg, kondisi ikan sehat.',
  })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;
}
