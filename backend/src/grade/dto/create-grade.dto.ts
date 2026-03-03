import {
  IsString,
  IsNumber,
  IsNotEmpty,
  IsOptional,
  IsArray,
  ValidateNested,
  Min,
  Max,
} from 'class-validator';
import { Type } from 'class-transformer';

class CreateGradeItemDto {
  @IsString()
  @IsNotEmpty()
  studentId: string;

  @IsNumber()
  @IsNotEmpty()
  @Min(0)
  @Max(100)
  score: number;

  @IsString()
  @IsOptional()
  note?: string;
}

export class CreateGradesDto {
  @IsString()
  @IsNotEmpty()
  evaluationId: string;

  @IsString()
  @IsNotEmpty()
  subjectId: string;

  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => CreateGradeItemDto)
  grades: CreateGradeItemDto[];
}

export class UpdateGradeDto {
  @IsNumber()
  @IsOptional()
  @Min(0)
  @Max(100)
  score?: number;

  @IsString()
  @IsOptional()
  note?: string;
}
