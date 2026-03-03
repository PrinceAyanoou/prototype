import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class SubjectService {
  constructor(private prisma: PrismaService) {}

  async createSubject(schoolId: string, name: string) {
    return this.prisma.subject.create({
      data: {
        schoolId,
        name,
      },
    });
  }

  async getAllSubjects(schoolId: string) {
    return this.prisma.subject.findMany({
      where: { schoolId },
      include: {
        teacherSubjects: {
          include: {
            teacher: true,
          },
        },
      },
    });
  }
}
