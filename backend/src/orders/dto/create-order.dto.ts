import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  OrderStatus,
  PaymentMethod,
  PaymentStatus,
  ProductType,
} from '@prisma/client';
import {
  IsDateString,
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsPositive,
  IsString,
  Min,
} from 'class-validator';

export class CreateOrderDto {
  @ApiPropertyOptional({
    example: '#ORD-2026-1206',
    description: 'Opsional; otomatis digenerate jika kosong',
  })
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  orderNumber?: string;

  @ApiProperty({ example: 'Budi Santoso' })
  @IsString()
  @IsNotEmpty()
  customerName: string;

  @ApiProperty({ example: '+62 812-9876-5432' })
  @IsString()
  @IsNotEmpty()
  customerPhone: string;

  @ApiPropertyOptional({ example: 'Pelanggan Tetap', default: 'Pesanan WhatsApp' })
  @IsOptional()
  @IsString()
  customerType?: string;

  @ApiPropertyOptional({ enum: ProductType, default: ProductType.LELE_SEGAR })
  @IsOptional()
  @IsEnum(ProductType)
  productType?: ProductType;

  @ApiPropertyOptional({ example: 'Grade Konsumsi (8-10 ekor / kg)' })
  @IsOptional()
  @IsString()
  productDetail?: string;

  @ApiProperty({ example: 20 })
  @IsNumber()
  @IsPositive()
  weightKg: number;

  @ApiProperty({ example: 25000 })
  @IsInt()
  @IsPositive()
  pricePerKg: number;

  @ApiPropertyOptional({
    example: 500000,
    description: 'Opsional; otomatis dihitung dari weightKg * pricePerKg jika kosong',
  })
  @IsOptional()
  @IsInt()
  @IsPositive()
  totalAmount?: number;

  @ApiPropertyOptional({ example: 0, default: 0 })
  @IsOptional()
  @IsInt()
  @Min(0)
  dpAmount?: number;

  @ApiPropertyOptional({ enum: PaymentMethod, default: PaymentMethod.COD })
  @IsOptional()
  @IsEnum(PaymentMethod)
  paymentMethod?: PaymentMethod;

  @ApiPropertyOptional({
    enum: PaymentStatus,
    default: PaymentStatus.BELUM_LUNAS,
  })
  @IsOptional()
  @IsEnum(PaymentStatus)
  paymentStatus?: PaymentStatus;

  @ApiPropertyOptional({ enum: OrderStatus, default: OrderStatus.DIPROSES })
  @IsOptional()
  @IsEnum(OrderStatus)
  status?: OrderStatus;

  @ApiPropertyOptional({ example: '2026-12-22T15:00:00.000Z' })
  @IsOptional()
  @IsDateString()
  pickupAt?: string;

  @ApiPropertyOptional({ example: 'Ambil di kolam sore hari' })
  @IsOptional()
  @IsString()
  scheduleNote?: string;
}
