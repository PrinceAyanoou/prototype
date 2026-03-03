import { Controller, Get, Post, Body, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { SubjectService } from './subject.service';

@Controller('subjects')
@UseGuards(JwtAuthGuard, RolesGuard)
export class SubjectController {
  constructor(private subjectService: SubjectService) {}

  @Post()
  @Roles('CREATOR', 'ADMIN')
  async createSubject(
    @GetUser('schoolId') schoolId: string,
    @Body('name') name: string,
  ) {
    return this.subjectService.createSubject(schoolId, name);
  }

  @Get()
  async getAllSubjects(@GetUser('schoolId') schoolId: string) {
    return this.subjectService.getAllSubjects(schoolId);
  }
}
