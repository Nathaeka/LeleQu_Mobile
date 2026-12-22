import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsNotEmpty, IsOptional, IsString } from 'class-validator';

export class CreateNotificationDto {
  @ApiPropertyOptional({
    example: 'clx123userid',
    description: 'Opsional; kosongkan untuk notifikasi broadcast ke semua user',
  })
  @IsOptional()
  @IsString()
  userId?: string;

  @ApiProperty({ example: 'Pengingat Monitoring Pagi' })
  @IsString()
  @IsNotEmpty()
  title: string;

  @ApiProperty({ example: 'Mohon lakukan pengecekan pH dan suhu Kolam A1.' })
  @IsString()
  @IsNotEmpty()
  message: string;

  @ApiPropertyOptional({ example: 'clx123orderid' })
  @IsOptional()
  @IsString()
  orderId?: string;
}
