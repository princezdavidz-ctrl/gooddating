import { IsString, IsUUID, MaxLength, MinLength } from 'class-validator';

export class PasswordResetConfirmDto {
  @IsUUID()
  challengeId!: string;

  @IsString()
  @MinLength(6)
  @MaxLength(6)
  code!: string;

  @IsString()
  @MinLength(10)
  @MaxLength(128)
  newPassword!: string;
}
