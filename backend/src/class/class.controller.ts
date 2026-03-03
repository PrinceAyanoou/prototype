import { Controller, Get, Post, Put, Body, Param, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { ClassService } from './class.service';

@Controller('classes')
@UseGuards(JwtAuthGuard, RolesGuard)
export class ClassController {
  constructor(private classService: ClassService) {}

  @Post()
  @Roles('CREATOR', 'ADMIN')
  async createClass(
    @GetUser('schoolId') schoolId: string,
    @GetUser('id') adminId: string,
    @Body() dto: any,
  ) {
    return this.classService.createClass(schoolId, dto, adminId);
  }

  @Get()
  @Roles('CREATOR', 'ADMIN')
  async getAllClasses(@GetUser('schoolId') schoolId: string) {
    return this.classService.getAllClasses(schoolId);
  }

  @Get(':id')
  @Roles('CREATOR', 'ADMIN')
  async getClassById(@Param('id') classId: string) {
    return this.classService.getClassById(classId);
  }

  @Put(':id')
  @Roles('CREATOR', 'ADMIN')
  async updateClass(@Param('id') classId: string, @Body() dto: any) {
    return this.classService.updateClass(classId, dto);
  }

  @Post(':id/evaluation-method')
  @Roles('CREATOR', 'ADMIN')
  async addEvaluationMethod(
    @Param('id') classId: string,
    @Body('name') name: string,
  ) {
    return this.classService.addEvaluationMethod(classId, name);
  }
}
