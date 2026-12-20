import { ApiPropertyOptional } from '@nestjs/swagger';
import { OrderStatus } from '@prisma/client';
import { Transform, Type } from 'class-transformer';
import { IsEnum, IsInt, IsOptional, IsString, Max, Min } from 'class-validator';

export class QueryOrdersDto {
  @ApiPropertyOptional({
    enum: OrderStatus,
    description: 'Filter status pesanan (MENUNGGU, DIPROSES, SELESAI, DIBATALKAN)',
  })
  @IsOptional()
  @Transform(({ value }) =>
    typeof value === 'string' ? value.trim().toUpperCase() : value,
  )
  @IsEnum(OrderStatus, {
    message:
      'Status pesanan harus salah satu dari MENUNGGU, DIPROSES, SELESAI, DIBATALKAN.',
  })
  status?: OrderStatus;

  @ApiPropertyOptional({
    description: 'Pencarian berdasarkan nomor pesanan atau nama pelanggan',
    example: 'ORD-2612',
  })
  @IsOptional()
  @IsString()
  search?: string;

  @ApiPropertyOptional({ default: 1, minimum: 1 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  page?: number = 1;

  @ApiPropertyOptional({ default: 10, minimum: 1, maximum: 100 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100)
  limit?: number = 10;
}
