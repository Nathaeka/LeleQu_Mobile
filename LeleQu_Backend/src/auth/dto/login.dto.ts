// Assisted-by: Antigravity:gemini-4-neon (2026-12-17)
import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString } from 'class-validator';

export class LoginDto {
  @ApiProperty({ example: 'bambang' })
  @IsString()
  @IsNotEmpty()
  username: string;

  @ApiProperty({ example: 'bambang123' })
  @IsString()
  @IsNotEmpty()
  password: string;
}
