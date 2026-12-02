import { IsOptional, IsString, IsUUID, MaxLength } from 'class-validator';

export class CreateBlockDto {
  @IsUUID() blockedUserId!: string;
  @IsOptional() @IsString() @MaxLength(250) reason?: string;
}