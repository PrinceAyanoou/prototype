import { Controller, Post, Body, Get, Param } from '@nestjs/common';
import { AuthService } from './auth.service';
import {
  RegisterSchoolDto,
  CompleteRegistrationDto,
  LoginAcademyDto,
  LoginParentDto,
} from './dto';

@Controller('auth')
export class AuthController {
  constructor(private authService: AuthService) {}

  @Post('register-school')
  async registerSchool(@Body() dto: RegisterSchoolDto) {
    return this.authService.registerSchool(dto);
  }

  @Post('complete-registration/:schoolId')
  async completeRegistration(
    @Param('schoolId') schoolId: string,
    @Body() dto: CompleteRegistrationDto,
  ) {
    return this.authService.completeSchoolRegistration(schoolId, dto);
  }

  @Post('login/academy')
  async loginAcademy(@Body() dto: LoginAcademyDto) {
    return this.authService.loginAcademy(
      dto.schoolCode,
      dto.role,
      dto.email,
      dto.password,
    );
  }

  @Post('login/parent')
  async loginParent(@Body() dto: LoginParentDto) {
    return this.authService.loginParent(dto.email, dto.password);
  }

  @Get('verify-school/:schoolCode')
  async verifySchoolCode(@Param('schoolCode') schoolCode: string) {
    return this.authService.verifySchoolCode(schoolCode);
  }
}
