import { ArrayMaxSize, IsArray, IsBoolean, IsEnum, IsInt, IsOptional, IsString, Max, MaxLength, Min, Validate, ValidatorConstraint, ValidatorConstraintInterface, ValidationArguments } from 'class-validator';
import { RelationshipIntent } from '@prisma/client';

@ValidatorConstraint({ name: 'ageRange', async: false })
class AgeRangeConstraint implements ValidatorConstraintInterface {
  validate(_: unknown, args: ValidationArguments) {
    const value = args.object as UpdatePreferencesDto;
    return value.minimumAge == null || value.maximumAge == null || value.minimumAge <= value.maximumAge;
  }
  defaultMessage() { return 'minimumAge must not exceed maximumAge.'; }
}

export class UpdatePreferencesDto {
  @IsOptional() @IsInt() @Min(18) @Max(80) @Validate(AgeRangeConstraint) minimumAge?: number;
  @IsOptional() @IsInt() @Min(18) @Max(80) @Validate(AgeRangeConstraint) maximumAge?: number;
  @IsOptional() @IsString() @MaxLength(40) locationScope?: string;
  @IsOptional() @IsBoolean() allowLongDistance?: boolean;
  @IsOptional() @IsInt() @Min(1) @Max(20000) maximumDistanceKm?: number;
  @IsOptional() @IsString() @MaxLength(100) educationPreference?: string;
  @IsOptional() @IsArray() @ArrayMaxSize(30) @IsString({ each: true }) @MaxLength(100, { each: true }) denominations?: string[];
  @IsOptional() @IsArray() @ArrayMaxSize(30) @IsString({ each: true }) @MaxLength(80, { each: true }) faithValues?: string[];
  @IsOptional() @IsEnum(RelationshipIntent) relationshipIntent?: RelationshipIntent;
  @IsOptional() @IsString() @MaxLength(100) marriageTimeline?: string;
  @IsOptional() @IsString() @MaxLength(100) churchImportance?: string;
}