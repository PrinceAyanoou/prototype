import { Controller, Get, Post, Body, Param, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { ClassroomService } from './classroom.service';

@Controller('classrooms')
@UseGuards(JwtAuthGuard, RolesGuard)
export class ClassroomController {
  constructor(private classroomService: ClassroomService) {}

  @Post()
  @Roles('CREATOR', 'ADMIN')
  async createClassroom(
    @GetUser('schoolId') schoolId: string,
    @GetUser('id') adminId: string,
    @Body() dto: any,
  ) {
    return this.classroomService.createClassroom(schoolId, dto, adminId);
  }

  @Get()
  @Roles('CREATOR', 'ADMIN')
  async getAllClassrooms(@GetUser('schoolId') schoolId: string) {
    return this.classroomService.getAllClassrooms(schoolId);
  }

  @Get('my-classrooms')
  @Roles('PROFESSOR')
  async getMyClassrooms(@GetUser('id') teacherId: string) {
    return this.classroomService.getClassroomsByTeacher(teacherId);
  }

  @Get(':id')
  async getClassroomById(@Param('id') classroomId: string) {
    return this.classroomService.getClassroomById(classroomId);
  }

  @Get(':id/statistics')
  async getClassroomStatistics(@Param('id') classroomId: string) {
    return this.classroomService.getClassroomStatistics(classroomId);
  }
}
