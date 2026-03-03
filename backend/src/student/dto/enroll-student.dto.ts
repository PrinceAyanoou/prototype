import {
  IsEmail,
  IsString,
  IsNotEmpty,
  IsOptional,
  IsDateString,
  MinLength,
  IsEnum,
} from 'class-validator';

enum GenderEnum {
  MALE = 'MALE',
  FEMALE = 'FEMALE',
}

export class EnrollStudentDto {
  @IsString()
  @IsNotEmpty()
  @MinLength(2)
  firstName: string;

  @IsString()
  @IsNotEmpty()
  @MinLength(2)
  lastName: string;

  @IsEnum(GenderEnum)
  @IsOptional()
  gender?: string;

  @IsDateString()
  @IsOptional()
  dateOfBirth?: string;

  @IsString()
  @IsOptional()
  placeOfBirth?: string;

  @IsString()
  @IsOptional()
  residence?: string;

  @IsString()
  @IsOptional()
  npi?: string;

  @IsEmail()
  @IsNotEmpty()
  parentEmail: string;

  @IsString()
  @IsNotEmpty()
  classroomId: string;

  @IsString()
  @IsOptional()
  @MinLength(2)
  parentFirstName?: string;

  @IsString()
  @IsOptional()
  @MinLength(2)
  parentLastName?: string;

  @IsEnum(GenderEnum)
  @IsOptional()
  parentGender?: string;

  @IsString()
  @IsOptional()
  parentPhone?: string;

  @IsString()
  @IsOptional()
  parentProfession?: string;
}
