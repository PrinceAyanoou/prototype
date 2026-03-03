import { Controller, Get, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { StatisticsService } from './statistics.service';

@Controller('statistics')
@UseGuards(JwtAuthGuard)
export class StatisticsController {
  constructor(private statisticsService: StatisticsService) {}

  @Get('dashboard')
  async getDashboardStats(
    @GetUser('schoolId') schoolId: string,
    @GetUser('role') role: string,
  ) {
    return this.statisticsService.getDashboardStats(schoolId, role);
  }
}
