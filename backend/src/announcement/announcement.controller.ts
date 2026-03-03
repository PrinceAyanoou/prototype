import { Controller, Get, Post, Body, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { GetUser } from '../auth/decorators/get-user.decorator';
import { AnnouncementService } from './announcement.service';

@Controller('announcements')
@UseGuards(JwtAuthGuard, RolesGuard)
export class AnnouncementController {
  constructor(private announcementService: AnnouncementService) {}

  @Post()
  @Roles('CREATOR', 'ADMIN')
  async createAnnouncement(
    @GetUser('schoolId') schoolId: string,
    @Body() dto: any,
  ) {
    return this.announcementService.createAnnouncement(schoolId, dto);
  }

  @Get()
  async getAnnouncements(
    @GetUser('schoolId') schoolId: string,
    @GetUser('role') userRole: string,
  ) {
    return this.announcementService.getAnnouncements(schoolId, userRole);
  }
}
