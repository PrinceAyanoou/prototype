import { Controller, Get, Post, Delete, Body, Param, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { ScheduleService } from './schedule.service';

@Controller('schedules')
@UseGuards(JwtAuthGuard, RolesGuard)
export class ScheduleController {
  constructor(private scheduleService: ScheduleService) {}

  @Post()
  @Roles('CREATOR', 'ADMIN')
  async createSchedule(@Body() dto: any) {
    return this.scheduleService.createSchedule(dto);
  }

  @Get('classroom/:classroomId')
  async getScheduleByClassroom(@Param('classroomId') classroomId: string) {
    return this.scheduleService.getScheduleByClassroom(classroomId);
  }

  @Get('teacher/:teacherId')
  async getScheduleByTeacher(@Param('teacherId') teacherId: string) {
    return this.scheduleService.getScheduleByTeacher(teacherId);
  }

  @Get('my-schedule')
  @Roles('PROFESSOR')
  async getMySchedule(@GetUser('id') teacherId: string) {
    return this.scheduleService.getScheduleByTeacher(teacherId);
  }

  @Delete(':id')
  @Roles('CREATOR', 'ADMIN')
  async deleteSchedule(@Param('id') scheduleId: string) {
    return this.scheduleService.deleteSchedule(scheduleId);
  }
}
