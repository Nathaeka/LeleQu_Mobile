import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsEnum, IsOptional, IsString, MaxLength } from 'class-validator';

export enum EmployeeOrderTargetStatus {
  MENUNGGU = 'MENUNGGU',
  DIPROSES = 'DIPROSES',
  SELESAI = 'SELESAI',
}

export class UpdateOrderStatusDto {
  @ApiProperty({
    enum: EmployeeOrderTargetStatus,
    description: 'Status baru pesanan (MENUNGGU -> DIPROSES -> SELESAI)',
    example: EmployeeOrderTargetStatus.DIPROSES,
  })
  @Transform(({ value }) =>
    typeof value === 'string' ? value.trim().toUpperCase() : value,
  )
  @IsEnum(EmployeeOrderTargetStatus, {
    message: 'Status pesanan harus berupa MENUNGGU, DIPROSES, atau SELESAI.',
  })
  status: EmployeeOrderTargetStatus;

  @ApiPropertyOptional({
    description: 'Catatan perubahan status pesanan (opsional)',
    example: 'Ikan sedang disortir dan ditimbang di kolam A1.',
  })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  note?: string;
}
