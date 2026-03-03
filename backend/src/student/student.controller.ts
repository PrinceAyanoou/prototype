import { Controller, Get, Post, Body, Param, Query, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { StudentService } from './student.service';
import { EnrollStudentDto } from './dto/enroll-student.dto';

@Controller('students')
@UseGuards(JwtAuthGuard, RolesGuard)
export class StudentController {
  constructor(private studentService: StudentService) {}

  @Post('enroll')
  @Roles('CREATOR', 'ADMIN')
  async enrollStudent(
    @GetUser('id') adminId: string,
    @Body() dto: EnrollStudentDto,
  ) {
    return this.studentService.enrollStudent(dto, adminId);
  }

  @Get()
  @Roles('CREATOR', 'ADMIN')
  async getAllStudents(@GetUser('schoolId') schoolId: string) {
    return this.studentService.getAllStudents(schoolId);
  }

  @Get('classroom/:classroomId')
  @Roles('CREATOR', 'ADMIN', 'PROFESSOR')
  async getStudentsByClassroom(@Param('classroomId') classroomId: string) {
    return this.studentService.getStudentsByClassroom(classroomId);
  }

  @Get('search')
  @Roles('CREATOR', 'ADMIN')
  async searchStudent(
    @GetUser('schoolId') schoolId: string,
    @Query('q') searchTerm: string,
  ) {
    return this.studentService.searchStudent(schoolId, searchTerm);
  }

  @Get('my-children')
  @Roles('PARENT')
  async getMyChildren(@GetUser('id') parentId: string) {
    return this.studentService.getMyChildren(parentId);
  }

  @Get(':id')
  async getStudentById(@Param('id') studentId: string) {
    return this.studentService.getStudentById(studentId);
  }
}
