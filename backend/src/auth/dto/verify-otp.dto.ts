import { IsString, IsUUID, Length, Matches } from 'class-validator';

export class VerifyOtpDto {
  @IsUUID()
  challengeId!: string;

  @IsString()
  @Length(5, 6)
  @Matches(/^\d{5,6}$/)
  code!: string;
}
