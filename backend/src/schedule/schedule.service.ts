import { Injectable, ConflictException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ScheduleService {
  constructor(private prisma: PrismaService) {}

  async createSchedule(dto: any) {
    // Vérifier les superpositions pour le professeur
    const existingSchedule = await this.prisma.schedule.findFirst({
      where: {
        teacherId: dto.teacherId,
        dayOfWeek: dto.dayOfWeek,
        OR: [
          {
            AND: [
              { startTime: { lte: dto.startTime } },
              { endTime: { gt: dto.startTime } },
            ],
          },
          {
            AND: [
              { startTime: { lt: dto.endTime } },
              { endTime: { gte: dto.endTime } },
            ],
          },
        ],
      },
    });

    if (existingSchedule) {
      throw new ConflictException(
        'Le professeur a déjà un cours à cet horaire',
      );
    }

    return this.prisma.schedule.create({
      data: {
        classroomId: dto.classroomId,
        teacherId: dto.teacherId,
        subjectId: dto.subjectId,
        dayOfWeek: dto.dayOfWeek,
        startTime: dto.startTime,
        endTime: dto.endTime,
      },
    });
  }

  async getScheduleByClassroom(classroomId: string) {
    return this.prisma.schedule.findMany({
      where: { classroomId },
      include: {
        teacher: {
          select: {
            firstName: true,
            lastName: true,
            phone: true,
            email: true,
          },
        },
      },
      orderBy: [{ dayOfWeek: 'asc' }, { startTime: 'asc' }],
    });
  }

  async getScheduleByTeacher(teacherId: string) {
    return this.prisma.schedule.findMany({
      where: { teacherId },
      include: {
        classroom: {
          include: {
            class: true,
          },
        },
      },
      orderBy: [{ dayOfWeek: 'asc' }, { startTime: 'asc' }],
    });
  }

  async deleteSchedule(scheduleId: string) {
    return this.prisma.schedule.delete({
      where: { id: scheduleId },
    });
  }
}
