import {
  IsString,
  IsNumber,
  IsNotEmpty,
  IsOptional,
  IsDateString,
  Min,
  IsEnum,
} from 'class-validator';

enum PaymentStatusEnum {
  PENDING = 'PENDING',
  PARTIAL = 'PARTIAL',
  PAID = 'PAID',
}

export class RecordPaymentDto {
  @IsString()
  @IsNotEmpty()
  studentId: string;

  @IsNumber()
  @IsNotEmpty()
  installmentNumber: number;

  @IsNumber()
  @IsNotEmpty()
  @Min(0)
  amount: number;

  @IsDateString()
  @IsOptional()
  paymentDate?: string;

  @IsEnum(PaymentStatusEnum)
  @IsOptional()
  status?: string;
}
