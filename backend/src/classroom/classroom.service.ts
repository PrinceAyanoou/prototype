import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ClassroomService {
  constructor(private prisma: PrismaService) {}

  async createClassroom(schoolId: string, dto: any, adminId: string) {
    // Obtenir le nom de la classe
    const classData = await this.prisma.class.findUnique({
      where: { id: dto.classId },
    });

    const classroomName = `${classData.name}-${dto.option}`;

    const classroom = await this.prisma.classroom.create({
      data: {
        schoolId,
        classId: dto.classId,
        option: dto.option,
        name: classroomName,
        academicYear: dto.academicYear || '2025-2026',
        maxStudents: dto.maxStudents,
        mainTeacherId: dto.mainTeacherId,
      },
    });

    // Assigner les matières avec professeurs et coefficients
    if (dto.subjects && dto.subjects.length > 0) {
      await this.prisma.classroomSubject.createMany({
        data: dto.subjects.map((subject: any) => ({
          classroomId: classroom.id,
          subjectId: subject.subjectId,
          teacherId: subject.teacherId,
          coefficient: subject.coefficient,
        })),
      });
    }

    // Log admin action
    await this.prisma.adminAction.create({
      data: {
        userId: adminId,
        action: `Création de la salle: ${classroomName}`,
        entityType: 'CLASSROOM',
        entityId: classroom.id,
      },
    });

    return classroom;
  }

  async getAllClassrooms(schoolId: string) {
    return this.prisma.classroom.findMany({
      where: { schoolId },
      include: {
        class: true,
        students: true,
        classroomSubjects: {
          include: {
            subject: true,
          },
        },
      },
    });
  }

  async getClassroomById(classroomId: string) {
    return this.prisma.classroom.findUnique({
      where: { id: classroomId },
      include: {
        class: {
          include: {
            evaluationMethods: true,
            paymentDeadlines: true,
          },
        },
        students: {
          include: {
            parent: true,
          },
        },
        classroomSubjects: {
          include: {
            subject: true,
          },
        },
        schedules: {
          include: {
            teacher: true,
          },
          orderBy: [
            { dayOfWeek: 'asc' },
            { startTime: 'asc' },
          ],
        },
      },
    });
  }

  async getClassroomStatistics(classroomId: string) {
    const classroom = await this.prisma.classroom.findUnique({
      where: { id: classroomId },
      include: {
        students: true,
        classroomSubjects: true,
      },
    });

    return {
      totalStudents: classroom.students.length,
      totalSubjects: classroom.classroomSubjects.length,
      maxStudents: classroom.maxStudents,
      academicYear: classroom.academicYear,
    };
  }

  async getClassroomsByTeacher(teacherId: string) {
    const classroomSubjects = await this.prisma.classroomSubject.findMany({
      where: { teacherId },
      include: {
        classroom: {
          include: {
            class: true,
            students: true,
          },
        },
        subject: true,
      },
    });

    return classroomSubjects;
  }
}
