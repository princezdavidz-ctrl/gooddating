import { ArrayMaxSize, IsArray, IsOptional, IsString, Length, MaxLength } from 'class-validator';

export class UpdateFaithDto {
  @IsString() @Length(2, 100) denomination!: string;
  @IsOptional() @IsString() @MaxLength(100) churchAttendance?: string;
  @IsOptional() @IsArray() @ArrayMaxSize(30) @IsString({ each: true }) @MaxLength(80, { each: true }) faithValues?: string[];
}