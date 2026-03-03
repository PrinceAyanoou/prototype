import {
  Injectable,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { RecordPaymentDto } from './dto/record-payment.dto';

@Injectable()
export class PaymentService {
  constructor(private prisma: PrismaService) {}

  async recordPayment(dto: RecordPaymentDto, adminId: string) {
    // Validation
    if (!dto.studentId || !dto.installmentNumber || !dto.amount) {
      throw new BadRequestException(
        'Champs requis: studentId, installmentNumber, amount',
      );
    }

    // Validation du montant
    if (dto.amount <= 0) {
      throw new BadRequestException('Le montant doit être supérieur à 0');
    }

    try {
      // Vérifier que l'élève existe
      const student = await this.prisma.student.findUnique({
        where: { id: dto.studentId },
        include: {
          classroom: {
            include: {
              class: true,
            },
          },
        },
      });

      if (!student) {
        throw new NotFoundException(
          `Élève avec l'ID ${dto.studentId} non trouvé`,
        );
      }

      const payment = await this.prisma.payment.create({
        data: {
          studentId: dto.studentId,
          installmentNumber: dto.installmentNumber,
          amount: dto.amount,
          paymentDate: dto.paymentDate ? new Date(dto.paymentDate) : new Date(),
          status: (dto.status || 'PAID') as any,
        },
      });

      // Log admin action
      await this.prisma.adminAction.create({
        data: {
          userId: adminId,
          action: `Enregistrement de paiement pour l'élève: ${student.firstName} ${student.lastName} - Montant: ${dto.amount}`,
          entityType: 'PAYMENT',
          entityId: payment.id,
        },
      });

      return {
        success: true,
        message: 'Paiement enregistré avec succès',
        data: payment,
      };
    } catch (error) {
      if (error instanceof NotFoundException || error instanceof BadRequestException) {
        throw error;
      }
      throw new BadRequestException(
        `Erreur lors de l'enregistrement du paiement: ${error.message}`,
      );
    }
  }

  async getPaymentsByStudent(studentId: string) {
    try {
      const student = await this.prisma.student.findUnique({
        where: { id: studentId },
        include: {
          classroom: {
            include: {
              class: {
                include: {
                  paymentDeadlines: true,
                },
              },
            },
          },
          payments: {
            orderBy: {
              paymentDate: 'desc',
            },
          },
        },
      });

      if (!student) {
        throw new NotFoundException('Élève non trouvé');
      }

      // Calculer les paiements en attente
      const paymentDeadlines = student.classroom.class.paymentDeadlines;
      const payments = student.payments;

      const paymentStatus = paymentDeadlines.map((deadline) => {
        const payment = payments.find(
          (p) => p.installmentNumber === deadline.installmentNumber,
        );

        return {
          installmentNumber: deadline.installmentNumber,
          deadline: deadline.deadline,
          expectedAmount: deadline.amount,
          paidAmount: payment?.amount || 0,
          status: payment?.status || 'PENDING',
          paymentDate: payment?.paymentDate,
        };
      });

      return {
        success: true,
        data: {
          student: {
            id: student.id,
            firstName: student.firstName,
            lastName: student.lastName,
            email: student.email,
          },
          paymentStatus,
          totalExpected: paymentDeadlines.reduce((sum, d) => sum + Number(d.amount), 0),
          totalPaid: payments.reduce((sum, p) => sum + Number(p.amount), 0),
        },
      };
    } catch (error) {
      if (error instanceof NotFoundException) throw error;
      throw new BadRequestException(
        'Erreur lors de la récupération des paiements',
      );
    }
  }

  async getUnpaidStudents(schoolId: string) {
    try {
      const students = await this.prisma.student.findMany({
        where: {
          classroom: {
            schoolId,
          },
        },
        include: {
          classroom: {
            include: {
              class: {
                include: {
                  paymentDeadlines: true,
                },
              },
            },
          },
          payments: true,
        },
      });

      // Filtrer les étudiants avec des paiements en retard
      const unpaidStudents = students
        .map((student) => {
          const totalExpected = student.classroom.class.paymentDeadlines.reduce(
            (sum, d) => sum + Number(d.amount),
            0,
          );
          const totalPaid = student.payments.reduce(
            (sum, p) => sum + Number(p.amount),
            0,
          );

          return {
            ...student,
            totalExpected,
            totalPaid,
            balance: totalExpected - totalPaid,
          };
        })
        .filter((student) => student.balance > 0)
        .sort((a, b) => b.balance - a.balance);

      return {
        success: true,
        count: unpaidStudents.length,
        data: unpaidStudents,
      };
    } catch (error) {
      throw new BadRequestException(
        'Erreur lors de la récupération des élèves en retard de paiement',
      );
    }
  }
}
