import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { PrismaModule } from './prisma/prisma.module';
import { AuthModule } from './auth/auth.module';
import { SchoolModule } from './school/school.module';
import { UserModule } from './user/user.module';
import { ClassModule } from './class/class.module';
import { ClassroomModule } from './classroom/classroom.module';
import { StudentModule } from './student/student.module';
import { SubjectModule } from './subject/subject.module';
import { GradeModule } from './grade/grade.module';
import { AbsenceModule } from './absence/absence.module';
import { AnnouncementModule } from './announcement/announcement.module';
import { PaymentModule } from './payment/payment.module';
import { ScheduleModule } from './schedule/schedule.module';
import { StatisticsModule } from './statistics/statistics.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
    }),
    PrismaModule,
    AuthModule,
    SchoolModule,
    UserModule,
    ClassModule,
    ClassroomModule,
    StudentModule,
    SubjectModule,
    GradeModule,
    AbsenceModule,
    AnnouncementModule,
    PaymentModule,
    ScheduleModule,
    StatisticsModule,
  ],
})
export class AppModule {}
