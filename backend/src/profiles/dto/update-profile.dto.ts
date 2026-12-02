import { IsEnum, IsOptional, IsString, Length, Matches, MaxLength } from 'class-validator';
import { Gender } from '@prisma/client';

export class UpdateProfileDto {
  @IsString() @Length(2, 100) fullName!: string;
  @IsEnum(Gender) gender!: Gender;
  @IsString() @Length(2, 100) city!: string;
  @IsOptional() @Matches(/^[A-Z]{2}$/) countryCode?: string;
  @IsOptional() @IsString() @MaxLength(500) bio?: string;
}