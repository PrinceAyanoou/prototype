import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class StatisticsService {
  constructor(private prisma: PrismaService) {}

  async getDashboardStats(schoolId: string, role: string) {
    const baseStats = {
      classCount: await this.prisma.class.count({ where: { schoolId } }),
      classroomCount: await this.prisma.classroom.count({ where: { schoolId } }),
      professorCount: await this.prisma.user.count({
        where: { schoolId, role: 'PROFESSOR' },
      }),
    };

    if (role === 'CREATOR') {
      return {
        ...baseStats,
        adminCount: await this.prisma.user.count({
          where: { schoolId, role: 'ADMIN' },
        }),
        studentCount: await this.prisma.student.count({
          where: { classroom: { schoolId } },
        }),
        totalAbsences: await this.prisma.absence.count({
          where: { classroom: { schoolId } },
        }),
        recentAnnouncements: await this.prisma.announcement.count({
          where: {
            schoolId,
            createdAt: {
              gte: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000), // 7 derniers jours
            },
          },
        }),
      };
    }

    if (role === 'ADMIN') {
      return {
        ...baseStats,
        studentCount: await this.prisma.student.count({
          where: { classroom: { schoolId } },
        }),
        totalAbsences: await this.prisma.absence.count({
          where: { classroom: { schoolId } },
        }),
      };
    }

    return baseStats;
  }
}
