import { IsEnum, IsNumber, IsOptional, IsPositive, IsString } from 'class-validator';
import { StockMutationType } from '@prisma/client';

export class CreateStockMutationDto {
    @IsEnum(StockMutationType)
    type!: StockMutationType; // IN atau OUT

    @IsString()
    title!: string;

    @IsNumber()
    @IsPositive()
    weightKg!: number;

    @IsOptional()
    @IsString()
    orderId?: string;

    @IsOptional()
    @IsString()
    createdById?: string;
}