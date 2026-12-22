import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { PeriodStatus } from '@prisma/client';
import { IsDateString, IsEnum, IsOptional } from 'class-validator';

export class UpdatePeriodStatusDto {
  @ApiProperty({ enum: PeriodStatus, example: PeriodStatus.PANEN })
  @IsEnum(PeriodStatus)
  status: PeriodStatus;

  @ApiPropertyOptional({
    example: '2027-03-15T00:00:00.000Z',
    description: 'Opsional; otomatis diisi waktu saat ini jika status diubah ke SELESAI',
  })
  @IsOptional()
  @IsDateString()
  endDate?: string;
}
