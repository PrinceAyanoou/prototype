import {
  Injectable,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateGradesDto, UpdateGradeDto } from './dto/create-grade.dto';

@Injectable()
export class GradeService {
  constructor(private prisma: PrismaService) {}

  async addGrades(teacherId: string, dto: CreateGradesDto) {
    // Validation
    if (!dto.evaluationId || !dto.subjectId) {
      throw new BadRequestException(
        'evaluationId et subjectId sont requis',
      );
    }

    if (!dto.grades || !Array.isArray(dto.grades) || dto.grades.length === 0) {
      throw new BadRequestException('Tableau de notes requis et non vide');
    }

    try {
      // Vérifier que la méthode d'évaluation existe
      const evaluation = await this.prisma.evaluationMethod.findUnique({
        where: { id: dto.evaluationId },
      });

      if (!evaluation) {
        throw new NotFoundException(
          `Méthode d'évaluation avec l'ID ${dto.evaluationId} non trouvée`,
        );
      }

      // Vérifier que la matière existe
      const subject = await this.prisma.subject.findUnique({
        where: { id: dto.subjectId },
      });

      if (!subject) {
        throw new NotFoundException(
          `Matière avec l'ID ${dto.subjectId} non trouvée`,
        );
      }

      const grades = [];
      for (const grade of dto.grades) {
        // Validation
        if (!grade.studentId || grade.score === undefined) {
          throw new BadRequestException(
            'Champs requis manquants: studentId, score',
          );
        }

        if (grade.score < 0 || grade.score > 100) {
          throw new BadRequestException(
            `Note invalide pour l'élève ${grade.studentId}: doit être entre 0 et 100`,
          );
        }

        // Vérifier que l'élève existe
        const student = await this.prisma.student.findUnique({
          where: { id: grade.studentId },
        });

        if (!student) {
          throw new NotFoundException(
            `Élève avec l'ID ${grade.studentId} non trouvé`,
          );
        }

        const createdGrade = await this.prisma.grade.create({
          data: {
            studentId: grade.studentId,
            subjectId: dto.subjectId,
            teacherId: teacherId,
            evaluationId: dto.evaluationId,
            score: grade.score,
          },
          include: {
            student: {
              select: {
                firstName: true,
                lastName: true,
              },
            },
            evaluationMethod: true,
          },
        });
        grades.push(createdGrade);
      }

      return grades;
    } catch (error) {
      if (error instanceof NotFoundException || error instanceof BadRequestException) {
        throw error;
      }
      throw new BadRequestException(
        `Erreur lors de la création des notes: ${error.message}`,
      );
    }
  }

  async getGradesByClassroom(classroomId: string, subjectId?: string) {
    try {
      // Vérifier que la salle existe
      const classroom = await this.prisma.classroom.findUnique({
        where: { id: classroomId },
      });

      if (!classroom) {
        throw new NotFoundException('Salle de classe non trouvée');
      }

      const where: any = {
        student: {
          classroomId,
        },
      };

      if (subjectId) {
        where.subjectId = subjectId;
      }

      return await this.prisma.grade.findMany({
        where,
        include: {
          student: true,
          evaluationMethod: true,
        },
        orderBy: [
          { student: { lastName: 'asc' } },
          { evaluationMethod: { name: 'asc' } },
        ],
      });
    } catch (error) {
      if (error instanceof NotFoundException) throw error;
      throw new BadRequestException('Erreur lors de la récupération des notes');
    }
  }

  async getGradesByStudent(studentId: string) {
    try {
      // Vérifier que l'élève existe
      const student = await this.prisma.student.findUnique({
        where: { id: studentId },
      });

      if (!student) {
        throw new NotFoundException('Élève non trouvé');
      }

      return await this.prisma.grade.findMany({
        where: { studentId },
        include: {
          evaluationMethod: true,
          subject: true,
          teacher: {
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
      if (error instanceof NotFoundException) throw error;
      throw new BadRequestException(
        'Erreur lors de la récupération des notes de l\'élève',
      );
    }
  }

  async updateGrade(gradeId: string, dto: UpdateGradeDto) {
    // Validation
    if (dto.score !== undefined && (dto.score < 0 || dto.score > 100)) {
      throw new BadRequestException('La note doit être entre 0 et 100');
    }

    try {
      // Vérifier que la note existe
      const existingGrade = await this.prisma.grade.findUnique({
        where: { id: gradeId },
      });

      if (!existingGrade) {
        throw new NotFoundException('Note non trouvée');
      }

      const updateData: any = {};
      if (dto.score !== undefined) updateData.score = dto.score;
      if (dto.note !== undefined) updateData.note = dto.note;

      return await this.prisma.grade.update({
        where: { id: gradeId },
        data: updateData,
        include: {
          student: true,
          evaluationMethod: true,
        },
      });
    } catch (error) {
      if (error instanceof NotFoundException || error instanceof BadRequestException) {
        throw error;
      }
      throw new BadRequestException(
        `Erreur lors de la mise à jour de la note: ${error.message}`,
      );
    }
  }
}
