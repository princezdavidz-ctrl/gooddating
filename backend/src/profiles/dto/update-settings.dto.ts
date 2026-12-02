import { IsBoolean, IsEnum, IsOptional } from 'class-validator';
import { Visibility } from '@prisma/client';

export class UpdateSettingsDto {
  @IsOptional() @IsEnum(Visibility) visibility?: Visibility;
  @IsOptional() @IsBoolean() showOnlineStatus?: boolean;
  @IsOptional() @IsBoolean() readReceipts?: boolean;
  @IsOptional() @IsBoolean() likesNotifications?: boolean;
  @IsOptional() @IsBoolean() matchesNotifications?: boolean;
  @IsOptional() @IsBoolean() messagesNotifications?: boolean;
}