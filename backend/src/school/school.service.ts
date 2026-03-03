import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class SchoolService {
  constructor(private prisma: PrismaService) {}

  async getSchoolInfo(schoolId: string) {
    return this.prisma.school.findUnique({
      where: { id: schoolId },
    });
  }

  async updateSchoolInfo(schoolId: string, dto: any) {
    return this.prisma.school.update({
      where: { id: schoolId },
      data: dto,
    });
  }

  async getSchoolStatistics(schoolId: string) {
    const [classCount, professorCount, classroomCount, adminCount, studentCount] = 
      await Promise.all([
        this.prisma.class.count({ where: { schoolId } }),
        this.prisma.user.count({ where: { schoolId, role: 'PROFESSOR' } }),
        this.prisma.classroom.count({ where: { schoolId } }),
        this.prisma.user.count({ where: { schoolId, role: 'ADMIN' } }),
        this.prisma.student.count({
          where: {
            classroom: {
              schoolId,
            },
          },
        }),
      ]);

    return {
      classCount,
      professorCount,
      classroomCount,
      adminCount,
      studentCount,
    };
  }
}
