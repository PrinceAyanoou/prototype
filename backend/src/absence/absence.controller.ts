import { Controller, Get, Post, Body, Param, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { AbsenceService } from './absence.service';
import { ReportAbsenceDto } from './dto/report-absence.dto';

@Controller('absences')
@UseGuards(JwtAuthGuard, RolesGuard)
export class AbsenceController {
  constructor(private absenceService: AbsenceService) {}

  @Post()
  @Roles('PROFESSOR')
  async reportAbsence(
    @GetUser('id') teacherId: string,
    @Body() dto: ReportAbsenceDto,
  ) {
    return this.absenceService.reportAbsence(dto, teacherId);
  }

  @Get('classroom/:classroomId')
  @Roles('CREATOR', 'ADMIN', 'PROFESSOR')
  async getAbsencesByClassroom(@Param('classroomId') classroomId: string) {
    return this.absenceService.getAbsencesByClassroom(classroomId);
  }

  @Get('student/:studentId')
  async getAbsencesByStudent(@Param('studentId') studentId: string) {
    return this.absenceService.getAbsencesByStudent(studentId);
  }

  @Get()
  @Roles('CREATOR', 'ADMIN')
  async getAllAbsences(@GetUser('schoolId') schoolId: string) {
    return this.absenceService.getAllAbsences(schoolId);
  }
}
