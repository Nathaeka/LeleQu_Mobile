import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { StockMutationType } from '@prisma/client';
import {
  IsEnum,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsPositive,
  IsString,
} from 'class-validator';

export class CreateStockMutationDto {
  @ApiProperty({ enum: StockMutationType, example: StockMutationType.IN })
  @IsEnum(StockMutationType)
  type: StockMutationType;

  @ApiProperty({ example: 'Penyesuaian Stok Panen Kolam A1' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ example: 25.5 })
  @IsNumber()
  @IsPositive()
  weightKg: number;

  @ApiPropertyOptional({ example: 'clx123orderid' })
  @IsOptional()
  @IsString()
  orderId?: string;
}
