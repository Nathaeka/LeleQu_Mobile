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

export class CreateHarvestRequestDto {
  @ApiProperty({
    description: 'ID kolam yang diajukan untuk panen seluruhnya',
    example: 'pond-klm-a2',
  })
  @IsString()
  @IsNotEmpty({ message: 'ID kolam wajib diisi.' })
  pondId: string;

  @ApiPropertyOptional({
    description:
      'ID periode budidaya aktif (opsional; otomatis memakai periode aktif kolam jika kosong)',
    example: 'period-klm-a2-1',
  })
  @IsOptional()
  @IsString()
  periodId?: string;

  @ApiPropertyOptional({
    description: 'Jenis komoditas/ukuran lele yang akan dipanen',
    example: 'Lele Konsumsi',
    default: 'Lele Konsumsi',
  })
  @IsOptional()
  @IsString()
  @MaxLength(120)
  commodityType?: string;

  @ApiProperty({
    description: 'Estimasi total berat panen seluruhnya dalam kilogram (> 0)',
    example: 185,
  })
  @Type(() => Number)
  @IsNumber({}, { message: 'Estimasi berat panen harus berupa angka.' })
  @IsPositive({ message: 'Estimasi jumlah panen (kg) harus lebih dari 0.' })
  weightKg: number;

  @ApiPropertyOptional({
    description: 'Estimasi jumlah ikan seluruhnya (ekor)',
    example: 1480,
    default: 0,
  })
  @IsOptional()
  @Type(() => Number)
  @IsInt({ message: 'Estimasi jumlah ekor harus bilangan bulat.' })
  @Min(0, { message: 'Estimasi jumlah ekor tidak boleh negatif.' })
  fishCount?: number;

  @ApiPropertyOptional({
    description: 'Tanggal rencana/pengajuan panen (ISO 8601)',
    example: '2026-12-21T07:00:00.000Z',
  })
  @IsOptional()
  @IsDateString({}, { message: 'Format tanggal pengajuan harus ISO 8601.' })
  harvestDate?: string;

  @ApiPropertyOptional({
    description: 'Alasan atau catatan pengajuan panen seluruhnya',
    example: 'Ukuran ikan sudah merata siap konsumsi dan masa budidaya tercapai.',
  })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;
}
