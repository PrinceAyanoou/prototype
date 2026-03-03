import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import * as bcrypt from 'bcrypt';

@Injectable()
export class UserService {
  constructor(private prisma: PrismaService) {}

  async createAdmin(schoolId: string, dto: any, creatorId: string) {
    const hashedPassword = await bcrypt.hash('0000', 10);

    const admin = await this.prisma.user.create({
      data: {
        ...dto,
        schoolId,
        password: hashedPassword,
        role: 'ADMIN',
      },
    });

    // Log admin action
    await this.prisma.adminAction.create({
      data: {
        userId: creatorId,
        action: `Ajout d'un administrateur: ${admin.firstName} ${admin.lastName}`,
        entityType: 'USER',
        entityId: admin.id,
      },
    });

    return admin;
  }

  async createProfessor(schoolId: string, dto: any, adminId: string) {
    const hashedPassword = await bcrypt.hash('0000', 10);

    const professor = await this.prisma.user.create({
      data: {
        schoolId,
        email: dto.email,
        password: hashedPassword,
        role: 'PROFESSOR',
        firstName: dto.firstName,
        lastName: dto.lastName,
        gender: dto.gender,
        npi: dto.npi,
        dateOfBirth: new Date(dto.dateOfBirth),
        placeOfBirth: dto.placeOfBirth,
        phone: dto.phone,
        residence: dto.residence,
        diploma: dto.diploma,
        schedule: dto.schedule,
        photoUrl: dto.photoUrl,
      },
    });

    // Assigner les matières
    if (dto.subjectIds && dto.subjectIds.length > 0) {
      await this.prisma.teacherSubject.createMany({
        data: dto.subjectIds.map((subjectId: string) => ({
          teacherId: professor.id,
          subjectId,
        })),
      });
    }

    // Log admin action
    await this.prisma.adminAction.create({
      data: {
        userId: adminId,
        action: `Ajout d'un professeur: ${professor.firstName} ${professor.lastName}`,
        entityType: 'USER',
        entityId: professor.id,
      },
    });

    return professor;
  }

  async getAllProfessors(schoolId: string) {
    return this.prisma.user.findMany({
      where: {
        schoolId,
        role: 'PROFESSOR',
      },
      include: {
        teachingSubjects: {
          include: {
            subject: true,
          },
        },
      },
    });
  }

  async getProfessorDetails(professorId: string) {
    return this.prisma.user.findUnique({
      where: { id: professorId },
      include: {
        teachingSubjects: {
          include: {
            subject: true,
          },
        },
        schedules: {
          include: {
            classroom: {
              include: {
                class: true,
              },
            },
          },
        },
      },
    });
  }

  async getAllAdmins(schoolId: string) {
    return this.prisma.user.findMany({
      where: {
        schoolId,
        role: 'ADMIN',
      },
      select: {
        id: true,
        email: true,
        firstName: true,
        lastName: true,
        gender: true,
        npi: true,
        dateOfBirth: true,
        placeOfBirth: true,
        position: true,
        diploma: true,
        createdAt: true,
      },
    });
  }

  async getAdminActions(schoolId: string) {
    return this.prisma.adminAction.findMany({
      where: {
        user: {
          schoolId,
          role: 'ADMIN',
        },
      },
      include: {
        user: {
          select: {
            email: true,
            firstName: true,
            lastName: true,
          },
        },
      },
      orderBy: {
        createdAt: 'desc',
      },
    });
  }

  async getProfile(userId: string) {
    return this.prisma.user.findUnique({
      where: { id: userId },
      include: {
        school: true,
        teachingSubjects: {
          include: {
            subject: true,
          },
        },
      },
    });
  }

  async updatePassword(userId: string, newPassword: string) {
    const hashedPassword = await bcrypt.hash(newPassword, 10);
    return this.prisma.user.update({
      where: { id: userId },
      data: { password: hashedPassword },
    });
  }
}
