import {
    IsDateString,
    IsEnum,
    IsNumber,
    IsOptional,
    IsPositive,
    IsString,
    Min,
} from 'class-validator';
import { PaymentMethod, PaymentStatus, ProductType } from '@prisma/client';

export class CreateOrderDto {
    @IsString()
    customerName!: string;

    @IsString()
    customerPhone!: string;

    @IsOptional()
    @IsString()
    customerType?: string;

    @IsOptional()
    @IsEnum(ProductType)
    productType?: ProductType;

    @IsOptional()
    @IsString()
    productDetail?: string;

    @IsNumber()
    @IsPositive()
    weightKg!: number;

    @IsNumber()
    @IsPositive()
    pricePerKg!: number;

    @IsOptional()
    @IsNumber()
    @Min(0)
    dpAmount?: number;

    @IsOptional()
    @IsEnum(PaymentMethod)
    paymentMethod?: PaymentMethod;

    @IsOptional()
    @IsEnum(PaymentStatus)
    paymentStatus?: PaymentStatus;

    @IsOptional()
    @IsDateString()
    pickupAt?: string;

    @IsOptional()
    @IsString()
    scheduleNote?: string;

    @IsOptional()
    @IsString()
    createdById?: string;
}