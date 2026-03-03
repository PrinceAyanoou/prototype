import { Controller, Get, Put, Body, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { SchoolService } from './school.service';

@Controller('school')
@UseGuards(JwtAuthGuard, RolesGuard)
export class SchoolController {
  constructor(private schoolService: SchoolService) {}

  @Get('info')
  @Roles('CREATOR', 'ADMIN')
  async getSchoolInfo(@GetUser('schoolId') schoolId: string) {
    return this.schoolService.getSchoolInfo(schoolId);
  }

  @Put('info')
  @Roles('CREATOR')
  async updateSchoolInfo(
    @GetUser('schoolId') schoolId: string,
    @Body() dto: any,
  ) {
    return this.schoolService.updateSchoolInfo(schoolId, dto);
  }

  @Get('statistics')
  @Roles('CREATOR', 'ADMIN')
  async getStatistics(@GetUser('schoolId') schoolId: string) {
    return this.schoolService.getSchoolStatistics(schoolId);
  }
}
