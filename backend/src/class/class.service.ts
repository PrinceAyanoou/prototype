import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ClassService {
  constructor(private prisma: PrismaService) {}

  async createClass(schoolId: string, dto: any, adminId: string) {
    const classData = await this.prisma.class.create({
      data: {
        schoolId,
        name: dto.name,
        tuitionAmount: dto.tuitionAmount,
        installments: dto.installments,
      },
    });

    // Créer les échéances de paiement
    if (dto.paymentDeadlines && dto.paymentDeadlines.length > 0) {
      await this.prisma.paymentDeadline.createMany({
        data: dto.paymentDeadlines.map((deadline: any) => ({
          classId: classData.id,
          installmentNumber: deadline.installmentNumber,
          deadline: new Date(deadline.deadline),
          amount: deadline.amount,
        })),
      });
    }

    // Créer les méthodes d'évaluation
    if (dto.evaluationMethods && dto.evaluationMethods.length > 0) {
      await this.prisma.evaluationMethod.createMany({
        data: dto.evaluationMethods.map((method: any) => ({
          classId: classData.id,
          name: method.name,
        })),
      });
    }

    // Log admin action
    await this.prisma.adminAction.create({
      data: {
        userId: adminId,
        action: `Création de la classe: ${classData.name}`,
        entityType: 'CLASS',
        entityId: classData.id,
      },
    });

    return classData;
  }

  async getAllClasses(schoolId: string) {
    return this.prisma.class.findMany({
      where: { schoolId },
      include: {
        classrooms: true,
        paymentDeadlines: {
          orderBy: {
            installmentNumber: 'asc',
          },
        },
        evaluationMethods: true,
      },
    });
  }

  async getClassById(classId: string) {
    return this.prisma.class.findUnique({
      where: { id: classId },
      include: {
        classrooms: {
          include: {
            students: true,
          },
        },
        paymentDeadlines: {
          orderBy: {
            installmentNumber: 'asc',
          },
        },
        evaluationMethods: true,
      },
    });
  }

  async updateClass(classId: string, dto: any) {
    return this.prisma.class.update({
      where: { id: classId },
      data: dto,
    });
  }

  async addEvaluationMethod(classId: string, name: string) {
    return this.prisma.evaluationMethod.create({
      data: {
        classId,
        name,
      },
    });
  }
}
