import { IsEnum, IsUUID } from 'class-validator';
export enum SwipeAction { LIKE = 'LIKE', PASS = 'PASS' }
export class SwipeDto {
  @IsUUID() targetUserId!: string;
  @IsEnum(SwipeAction) action!: SwipeAction;
}