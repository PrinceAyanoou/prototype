import { Controller, Get, Post, Put, Body, Param, Query, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { GradeService } from './grade.service';
import { CreateGradesDto, UpdateGradeDto } from './dto/create-grade.dto';

@Controller('grades')
@UseGuards(JwtAuthGuard, RolesGuard)
export class GradeController {
  constructor(private gradeService: GradeService) {}

  @Post()
  @Roles('PROFESSOR')
  async addGrades(
    @GetUser('id') teacherId: string,
    @Body() dto: CreateGradesDto,
  ) {
    return this.gradeService.addGrades(teacherId, dto);
  }

  @Get('classroom/:classroomId')
  @Roles('CREATOR', 'ADMIN', 'PROFESSOR')
  async getGradesByClassroom(
    @Param('classroomId') classroomId: string,
    @Query('subjectId') subjectId?: string,
  ) {
    return this.gradeService.getGradesByClassroom(classroomId, subjectId);
  }

  @Get('student/:studentId')
  async getGradesByStudent(@Param('studentId') studentId: string) {
    return this.gradeService.getGradesByStudent(studentId);
  }

  @Put(':id')
  @Roles('PROFESSOR')
  async updateGrade(
    @Param('id') gradeId: string,
    @Body() dto: UpdateGradeDto,
  ) {
    return this.gradeService.updateGrade(gradeId, dto);
  }
}
