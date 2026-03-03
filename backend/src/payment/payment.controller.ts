import { Controller, Get, Post, Body, Param, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { PaymentService } from './payment.service';
import { RecordPaymentDto } from './dto/record-payment.dto';

@Controller('payments')
@UseGuards(JwtAuthGuard, RolesGuard)
export class PaymentController {
  constructor(private paymentService: PaymentService) {}

  @Post()
  @Roles('ADMIN')
  async recordPayment(
    @GetUser('id') adminId: string,
    @Body() dto: RecordPaymentDto,
  ) {
    return this.paymentService.recordPayment(dto, adminId);
  }

  @Get('student/:studentId')
  async getPaymentsByStudent(@Param('studentId') studentId: string) {
    return this.paymentService.getPaymentsByStudent(studentId);
  }

  @Get('unpaid')
  @Roles('CREATOR', 'ADMIN')
  async getUnpaidStudents(@GetUser('schoolId') schoolId: string) {
    return this.paymentService.getUnpaidStudents(schoolId);
  }
}
