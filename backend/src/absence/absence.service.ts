import {
  Injectable,
  BadRequestException,
  NotFoundException,
  ConflictException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { ReportAbsenceDto } from './dto/report-absence.dto';

@Injectable()
export class AbsenceService {
  constructor(private prisma: PrismaService) {}

  async reportAbsence(dto: ReportAbsenceDto, teacherId: string) {
    // Validation
    if (!dto.studentId || !dto.classroomId || !dto.date) {
      throw new BadRequestException(
        'Champs requis: studentId, classroomId, date',
      );
    }

    try {
      // Vérifier que l'élève existe
      const student = await this.prisma.student.findUnique({
        where: { id: dto.studentId },
      });

      if (!student) {
        throw new NotFoundException(
          `Élève avec l'ID ${dto.studentId} non trouvé`,
        );
      }

      // Vérifier que la salle existe
      const classroom = await this.prisma.classroom.findUnique({
        where: { id: dto.classroomId },
      });

      if (!classroom) {
        throw new NotFoundException('Salle de classe non trouvée');
      }

      // Vérifier qu'il n'existe pas déjà une absence pour cet élève à cette date
      const existingAbsence = await this.prisma.absence.findFirst({
        where: {
          studentId: dto.studentId,
          classroomId: dto.classroomId,
          date: {
            gte: new Date(new Date(dto.date).setHours(0, 0, 0, 0)),
            lt: new Date(new Date(dto.date).setHours(23, 59, 59, 999)),
          },
        },
      });

      if (existingAbsence) {
        throw new ConflictException(
          'Une absence existe déjà pour cet élève à cette date',
        );
      }

      return await this.prisma.absence.create({
        data: {
          studentId: dto.studentId,
          classroomId: dto.classroomId,
          reportedById: teacherId,
          date: new Date(dto.date),
          reason: dto.reason || '',
        },
        include: {
          student: {
            include: {
              parent: {
                select: {
                  id: true,
                  firstName: true,
                  lastName: true,
                  email: true,
                },
              },
            },
          },
          classroom: {
            select: {
              id: true,
              name: true,
            },
          },
        },
      });
    } catch (error) {
      if (
        error instanceof NotFoundException ||
        error instanceof BadRequestException ||
        error instanceof ConflictException
      ) {
        throw error;
      }
      throw new BadRequestException(
        `Erreur lors du signalement de l'absence: ${error.message}`,
      );
    }
  }

  async getAbsencesByClassroom(classroomId: string) {
    try {
      // Vérifier que la salle existe
      const classroom = await this.prisma.classroom.findUnique({
        where: { id: classroomId },
      });

      if (!classroom) {
        throw new NotFoundException('Salle de classe non trouvée');
      }

      return await this.prisma.absence.findMany({
        where: { classroomId },
        include: {
          student: {
            select: {
              id: true,
              firstName: true,
              lastName: true,
            },
          },
          reportedBy: {
            select: {
              firstName: true,
              lastName: true,
            },
          },
        },
        orderBy: {
          date: 'desc',
        },
      });
    } catch (error) {
      if (error instanceof NotFoundException) throw error;
      throw new BadRequestException(
        'Erreur lors de la récupération des absences',
      );
    }
  }

  async getAbsencesByStudent(studentId: string) {
    try {
      // Vérifier que l'élève existe
      const student = await this.prisma.student.findUnique({
        where: { id: studentId },
      });

      if (!student) {
        throw new NotFoundException('Élève non trouvé');
      }

      return await this.prisma.absence.findMany({
        where: { studentId },
        include: {
          classroom: {
            select: {
              id: true,
              name: true,
            },
          },
          reportedBy: {
            select: {
              firstName: true,
              lastName: true,
            },
          },
        },
        orderBy: {
          date: 'desc',
        },
      });
    } catch (error) {
      if (error instanceof NotFoundException) throw error;
      throw new BadRequestException(
        'Erreur lors de la récupération des absences de l\'élève',
      );
    }
  }

  async getAllAbsences(schoolId: string) {
    try {
      return await this.prisma.absence.findMany({
        where: {
          classroom: {
            schoolId,
          },
        },
        include: {
          student: {
            select: {
              id: true,
              firstName: true,
              lastName: true,
            },
          },
          classroom: {
            include: {
              class: {
                select: {
                  id: true,
                  name: true,
                },
              },
            },
          },
          reportedBy: {
            select: {
              firstName: true,
              lastName: true,
            },
          },
        },
        orderBy: {
          createdAt: 'desc',
        },
      });
    } catch (error) {
      throw new BadRequestException(
        'Erreur lors de la récupération de toutes les absences',
      );
    }
  }
}
