import { Controller, Get, Post, Put, Body, Param, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { UserService } from './user.service';

@Controller('users')
@UseGuards(JwtAuthGuard, RolesGuard)
export class UserController {
  constructor(private userService: UserService) {}

  @Post('admin')
  @Roles('CREATOR')
  async createAdmin(
    @GetUser('schoolId') schoolId: string,
    @GetUser('id') creatorId: string,
    @Body() dto: any,
  ) {
    return this.userService.createAdmin(schoolId, dto, creatorId);
  }

  @Post('professor')
  @Roles('CREATOR', 'ADMIN')
  async createProfessor(
    @GetUser('schoolId') schoolId: string,
    @GetUser('id') adminId: string,
    @Body() dto: any,
  ) {
    return this.userService.createProfessor(schoolId, dto, adminId);
  }

  @Get('professors')
  @Roles('CREATOR', 'ADMIN')
  async getAllProfessors(@GetUser('schoolId') schoolId: string) {
    return this.userService.getAllProfessors(schoolId);
  }

  @Get('professor/:id')
  @Roles('CREATOR', 'ADMIN')
  async getProfessorDetails(@Param('id') professorId: string) {
    return this.userService.getProfessorDetails(professorId);
  }

  @Get('admins')
  @Roles('CREATOR')
  async getAllAdmins(@GetUser('schoolId') schoolId: string) {
    return this.userService.getAllAdmins(schoolId);
  }

  @Get('admin-actions')
  @Roles('CREATOR')
  async getAdminActions(@GetUser('schoolId') schoolId: string) {
    return this.userService.getAdminActions(schoolId);
  }

  @Get('profile')
  async getProfile(@GetUser('id') userId: string) {
    return this.userService.getProfile(userId);
  }

  @Put('password')
  async updatePassword(
    @GetUser('id') userId: string,
    @Body('newPassword') newPassword: string,
  ) {
    return this.userService.updatePassword(userId, newPassword);
  }
}
