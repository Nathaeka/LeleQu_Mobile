import { IsEmail, IsOptional, IsString, MinLength } from 'class-validator';

export class RegisterDto {
    @IsString()
    username!: string;

    @IsString()
    @MinLength(6, { message: 'Password minimal 6 karakter' })
    password!: string;

    @IsString()
    fullName!: string;

    @IsOptional()
    @IsEmail({}, { message: 'Format email tidak valid' })
    email?: string;

    @IsOptional()
    @IsString()
    phone?: string;

    @IsOptional()
    @IsString()
    jobTitle?: string;
}