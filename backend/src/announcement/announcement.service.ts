import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class AnnouncementService {
  constructor(private prisma: PrismaService) {}

  async createAnnouncement(schoolId: string, dto: any) {
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 30); // 30 jours

    return this.prisma.announcement.create({
      data: {
        schoolId,
        title: dto.title,
        content: dto.content,
        targetRoles: JSON.stringify(dto.targetRoles),
        expiresAt,
      },
    });
  }

  async getAnnouncements(schoolId: string, userRole: string) {
    const now = new Date();
    
    const announcements = await this.prisma.announcement.findMany({
      where: {
        schoolId,
        expiresAt: {
          gte: now,
        },
      },
      orderBy: {
        createdAt: 'desc',
      },
    });

    // Filtrer par rôle
    return announcements.filter((announcement) => {
      const targetRoles = JSON.parse(announcement.targetRoles);
      return targetRoles.includes(userRole);
    });
  }

  // Tâche CRON pour supprimer les annonces expirées (à configurer)
  async cleanExpiredAnnouncements() {
    const now = new Date();
    return this.prisma.announcement.deleteMany({
      where: {
        expiresAt: {
          lt: now,
        },
      },
    });
  }
}
