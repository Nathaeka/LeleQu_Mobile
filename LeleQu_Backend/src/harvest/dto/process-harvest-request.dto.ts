import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsEnum, IsOptional, IsString, MaxLength } from 'class-validator';

export enum HarvestRequestDecision {
  APPROVE = 'APPROVE',
  REJECT = 'REJECT',
}

export class ProcessHarvestRequestDto {
  @ApiProperty({
    enum: HarvestRequestDecision,
    description: 'Keputusan persetujuan manager/admin (APPROVE atau REJECT)',
    example: HarvestRequestDecision.APPROVE,
  })
  @IsEnum(HarvestRequestDecision, {
    message: 'Action harus berupa APPROVE atau REJECT.',
  })
  action: HarvestRequestDecision;

  @ApiPropertyOptional({
    description: 'Alasan penolakan (disarankan diisi jika action = REJECT)',
    example: 'Ukuran ikan masih perlu 1 minggu pembesaran lagi.',
  })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  rejectionReason?: string;
}
