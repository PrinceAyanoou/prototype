import { Injectable, UnauthorizedException, ConflictException, NotFoundException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { PrismaService } from '../prisma/prisma.service';
import * as bcrypt from 'bcrypt';
import { nanoid } from 'nanoid';

@Injectable()
export class AuthService {
  constructor(
    private prisma: PrismaService,
    private jwtService: JwtService,
  ) {}

  async registerSchool(dto: any) {
    // Vérifier si l'email existe déjà
    const existingSchool = await this.prisma.school.findUnique({
      where: { email: dto.email },
    });

    if (existingSchool) {
      throw new ConflictException('Cette adresse email est déjà utilisée');
    }

    // Générer un code d'école unique
    const schoolCode = nanoid(10).toUpperCase();

    // Créer l'école
    const school = await this.prisma.school.create({
      data: {
        schoolCode,
        name: dto.name,
        poBox: dto.poBox,
        city: dto.city,
        founderName: dto.founderName,
        email: dto.email,
        phone: dto.phone,
        description: dto.description,
        photoUrl: dto.photoUrl,
      },
    });

    return {
      schoolCode,
      school,
    };
  }

  async completeSchoolRegistration(schoolId: string, dto: any) {
    // Hasher le mot de passe
    const hashedPassword = await bcrypt.hash(dto.password, 10);

    // Créer l'utilisateur créateur
    const creator = await this.prisma.user.create({
      data: {
        schoolId,
        email: dto.email,
        password: hashedPassword,
        role: 'CREATOR',
        firstName: dto.firstName,
        lastName: dto.lastName,
        gender: dto.gender,
        isActive: true,
      },
      include: {
        school: true,
      },
    });

    // Générer le token JWT
    const token = this.generateToken(creator);

    return {
      user: this.sanitizeUser(creator),
      school: creator.school,
      token,
    };
  }

  async loginAcademy(schoolCode: string, role: string, email: string, password: string) {
    // Vérifier si l'école existe
    const school = await this.prisma.school.findUnique({
      where: { schoolCode },
    });

    if (!school) {
      throw new NotFoundException("Cette école n'existe pas");
    }

    // Chercher l'utilisateur
    const user = await this.prisma.user.findFirst({
      where: {
        schoolId: school.id,
        email,
        role: role as any,
      },
      include: {
        school: true,
      },
    });

    if (!user) {
      throw new UnauthorizedException('Identifiants incorrects');
    }

    // Vérifier le mot de passe
    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      throw new UnauthorizedException('Identifiants incorrects');
    }

    // Générer le token
    const token = this.generateToken(user);

    return {
      user: this.sanitizeUser(user),
      school,
      token,
    };
  }

  async loginParent(email: string, password: string) {
    // Chercher l'élève par email
    const student = await this.prisma.student.findUnique({
      where: { email },
      include: {
        parent: {
          include: {
            school: true,
          },
        },
        classroom: {
          include: {
            class: true,
          },
        },
      },
    });

    if (!student) {
      throw new UnauthorizedException('Identifiants incorrects');
    }

    // Vérifier le mot de passe
    const isPasswordValid = await bcrypt.compare(password, student.password);
    if (!isPasswordValid) {
      throw new UnauthorizedException('Identifiants incorrects');
    }

    // Générer le token pour le parent
    const token = this.generateToken({
      id: student.parent.id,
      schoolId: student.parent.schoolId,
      email: student.parent.email,
      role: 'PARENT',
    });

    return {
      parent: this.sanitizeUser(student.parent),
      school: student.parent.school,
      token,
    };
  }

  async verifySchoolCode(schoolCode: string) {
    const school = await this.prisma.school.findUnique({
      where: { schoolCode },
    });

    if (!school) {
      throw new NotFoundException("Cette école n'existe pas");
    }

    return { exists: true, school };
  }

  private generateToken(user: any) {
    const payload = {
      sub: user.id,
      schoolId: user.schoolId,
      email: user.email,
      role: user.role,
    };
    return this.jwtService.sign(payload);
  }

  private sanitizeUser(user: any) {
    const { password, ...sanitized } = user;
    return sanitized;
  }
}
