import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { PaymentMethod, PaymentStatus, ProductType } from '@prisma/client';
import { Type } from 'class-transformer';
import {
  IsArray,
  IsDateString,
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsPositive,
  IsString,
  MaxLength,
  Min,
  ValidateNested,
} from 'class-validator';

export class CreateOrderItemDto {
  @ApiPropertyOptional({
    enum: ProductType,
    default: ProductType.LELE_SEGAR,
  })
  @IsOptional()
  @IsEnum(ProductType)
  productType?: ProductType = ProductType.LELE_SEGAR;

  @ApiProperty({ example: 'Lele Segar Konsumsi' })
  @IsString()
  @IsNotEmpty({ message: 'Nama produk wajib diisi.' })
  productName: string;

  @ApiPropertyOptional({ example: '7-8 ekor/kg' })
  @IsOptional()
  @IsString()
  sizeGrade?: string;

  @ApiProperty({ example: 20 })
  @Type(() => Number)
  @IsNumber()
  @IsPositive({ message: 'Jumlah pesanan (kg) harus lebih dari 0.' })
  quantityKg: number;

  @ApiPropertyOptional({ example: 160 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  fishCount?: number;

  @ApiProperty({ example: 25000 })
  @Type(() => Number)
  @IsInt()
  @IsPositive({ message: 'Harga satuan per kg harus lebih dari 0.' })
  unitPrice: number;
}

export class CreateOrderDto {
  @ApiProperty({ example: 'Warung Pecel Lele Pak Budi' })
  @IsString()
  @IsNotEmpty({ message: 'Nama pelanggan wajib diisi.' })
  customerName: string;

  @ApiProperty({ example: '081234567890' })
  @IsString()
  @IsNotEmpty({ message: 'Nomor telepon pelanggan wajib diisi.' })
  customerPhone: string;

  @ApiPropertyOptional({ example: 'Pesanan WhatsApp' })
  @IsOptional()
  @IsString()
  customerType?: string;

  @ApiPropertyOptional({
    enum: ProductType,
    default: ProductType.LELE_SEGAR,
  })
  @IsOptional()
  @IsEnum(ProductType)
  productType?: ProductType = ProductType.LELE_SEGAR;

  @ApiPropertyOptional({ example: 'Lele konsumsi ukuran 7-8 ekor/kg' })
  @IsOptional()
  @IsString()
  productDetail?: string;

  @ApiPropertyOptional({
    description: 'Total berat (kg) jika items tidak dikirim',
    example: 25,
  })
  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  @IsPositive({ message: 'Berat pesanan harus lebih dari 0.' })
  weightKg?: number;

  @ApiPropertyOptional({
    description: 'Harga per kg (Rp) jika items tidak dikirim',
    example: 25000,
  })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @IsPositive({ message: 'Harga per kg harus lebih dari 0.' })
  pricePerKg?: number;

  @ApiPropertyOptional({
    enum: PaymentMethod,
    default: PaymentMethod.COD,
  })
  @IsOptional()
  @IsEnum(PaymentMethod)
  paymentMethod?: PaymentMethod = PaymentMethod.COD;

  @ApiPropertyOptional({
    enum: PaymentStatus,
    default: PaymentStatus.BELUM_LUNAS,
  })
  @IsOptional()
  @IsEnum(PaymentStatus)
  paymentStatus?: PaymentStatus = PaymentStatus.BELUM_LUNAS;

  @ApiPropertyOptional({ default: 0 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  dpAmount?: number = 0;

  @ApiPropertyOptional({ example: '2026-12-21T09:00:00.000Z' })
  @IsOptional()
  @IsDateString()
  pickupAt?: string;

  @ApiPropertyOptional({ example: 'Diambil di kolam pagi hari' })
  @IsOptional()
  @IsString()
  scheduleNote?: string;

  @ApiPropertyOptional({ example: 'Pisahkan plastik per 5 kg' })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  notes?: string;

  @ApiPropertyOptional({
    description:
      'ID pegawai yang ditugaskan memproses pesanan (opsional; jika kosong seluruh pegawai aktif akan mendapat notifikasi)',
  })
  @IsOptional()
  @IsString()
  assignedEmployeeId?: string;

  @ApiPropertyOptional({
    type: [CreateOrderItemDto],
    description: 'Daftar komoditas/produk pada pesanan',
  })
  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => CreateOrderItemDto)
  items?: CreateOrderItemDto[];
}
