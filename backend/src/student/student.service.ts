import {
  Injectable,
  ConflictException,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { EnrollStudentDto } from './dto/enroll-student.dto';
import * as bcrypt from 'bcrypt';

@Injectable()
export class StudentService {
  constructor(private prisma: PrismaService) {}

  async enrollStudent(dto: EnrollStudentDto, adminId: string) {
    // Validation des données requises
    if (!dto.parentEmail || !dto.classroomId || !dto.firstName || !dto.lastName) {
      throw new BadRequestException(
        'Email parent, salle, prénom et nom de l\'élève sont requis',
      );
    }

    try {
      // Vérifier si l'email existe déjà
      const existingStudent = await this.prisma.student.findUnique({
        where: { email: dto.parentEmail },
      });

      if (existingStudent) {
        throw new ConflictException('Cet email est déjà utilisé');
      }

      // Vérifier que la salle existe
      const classroom = await this.prisma.classroom.findUnique({
        where: { id: dto.classroomId },
      });

      if (!classroom) {
        throw new NotFoundException('Salle de classe non trouvée');
      }

      // Vérifier si le parent existe déjà, sinon le créer
      let parent = await this.prisma.user.findFirst({
        where: {
          email: dto.parentEmail,
          role: 'PARENT',
        },
      });

      if (!parent) {
        const hashedPassword = await bcrypt.hash('0000', 10);
        parent = await this.prisma.user.create({
          data: {
            schoolId: classroom.schoolId,
            email: dto.parentEmail,
            password: hashedPassword,
            role: 'PARENT',
            firstName: dto.parentFirstName || 'Parent',
            lastName: dto.parentLastName || 'Défaut',
            gender: (dto.parentGender || 'MALE') as any,
            phone: dto.parentPhone,
            profession: dto.parentProfession,
          },
        });
      }

      // Créer l'élève
      const hashedPassword = await bcrypt.hash('0000', 10);
      const student = await this.prisma.student.create({
        data: {
          classroomId: dto.classroomId,
          parentId: parent.id,
          firstName: dto.firstName,
          lastName: dto.lastName,
          gender: (dto.gender || 'MALE') as any,
          npi: dto.npi,
          dateOfBirth: dto.dateOfBirth ? new Date(dto.dateOfBirth) : null,
          placeOfBirth: dto.placeOfBirth,
          residence: dto.residence,
          email: dto.parentEmail,
          password: hashedPassword,
        },
      });

      // Log admin action
      await this.prisma.adminAction.create({
        data: {
          userId: adminId,
          action: `Inscription de l'élève: ${student.firstName} ${student.lastName}`,
          entityType: 'STUDENT',
          entityId: student.id,
        },
      });

      return {
        success: true,
        message: 'Élève inscrit avec succès',
        data: student,
      };
    } catch (error) {
      if (error instanceof ConflictException || error instanceof NotFoundException) {
        throw error;
      }
      throw new BadRequestException(
        `Erreur lors de l'inscription: ${error.message}`,
      );
    }
  }

  async getAllStudents(schoolId: string) {
    try {
      return await this.prisma.student.findMany({
        where: {
          classroom: {
            schoolId,
          },
        },
        include: {
          parent: {
            select: {
              id: true,
              firstName: true,
              lastName: true,
              email: true,
            },
          },
          classroom: {
            include: {
              class: true,
            },
          },
        },
        orderBy: [
          { lastName: 'asc' },
          { firstName: 'asc' },
        ],
      });
    } catch (error) {
      throw new BadRequestException('Erreur lors de la récupération des élèves');
    }
  }

  async getStudentsByClassroom(classroomId: string) {
    try {
      const classroom = await this.prisma.classroom.findUnique({
        where: { id: classroomId },
      });

      if (!classroom) {
        throw new NotFoundException('Salle de classe non trouvée');
      }

      return await this.prisma.student.findMany({
        where: { classroomId },
        include: {
          parent: {
            select: {
              id: true,
              firstName: true,
              lastName: true,
              email: true,
            },
          },
          classroom: {
            include: {
              class: true,
            },
          },
        },
      });
    } catch (error) {
      if (error instanceof NotFoundException) throw error;
      throw new BadRequestException('Erreur lors de la récupération des élèves');
    }
  }

  async getStudentById(studentId: string) {
    try {
      const student = await this.prisma.student.findUnique({
        where: { id: studentId },
        include: {
          parent: {
            select: {
              id: true,
              firstName: true,
              lastName: true,
              email: true,
            },
          },
          classroom: {
            include: {
              class: true,
            },
          },
          grades: {
            include: {
              evaluationMethod: true,
            },
          },
          absences: {
            include: {
              reportedBy: {
                select: {
                  firstName: true,
                  lastName: true,
                },
              },
            },
          },
          payments: true,
        },
      });

      if (!student) {
        throw new NotFoundException('Élève non trouvé');
      }

      return student;
    } catch (error) {
      if (error instanceof NotFoundException) throw error;
      throw new BadRequestException('Erreur lors de la récupération de l\'élève');
    }
  }

  async searchStudent(schoolId: string, searchTerm: string) {
    try {
      if (!searchTerm || searchTerm.trim().length === 0) {
        throw new BadRequestException('Le terme de recherche est requis');
      }

      return await this.prisma.student.findMany({
        where: {
          classroom: {
            schoolId,
          },
          OR: [
            {
              firstName: {
                contains: searchTerm,
              },
            },
            {
              lastName: {
                contains: searchTerm,
              },
            },
            {
              email: {
                contains: searchTerm,
              },
            },
          ],
        },
        include: {
          parent: {
            select: {
              id: true,
              firstName: true,
              lastName: true,
            },
          },
          classroom: {
            include: {
              class: true,
            },
          },
        },
        take: 20,
      });
    } catch (error) {
      if (error instanceof BadRequestException) throw error;
      throw new BadRequestException('Erreur lors de la recherche');
    }
  }

  async getMyChildren(parentId: string) {
    try {
      return await this.prisma.student.findMany({
        where: { parentId },
        include: {
          classroom: {
            include: {
              class: true,
            },
          },
          grades: {
            take: 5,
            orderBy: { createdAt: 'desc' },
          },
          absences: {
            take: 5,
            orderBy: { date: 'desc' },
          },
        },
      });
    } catch (error) {
      throw new BadRequestException('Erreur lors de la récupération des enfants');
    }
  }
}

