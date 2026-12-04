import { ConflictException, Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcrypt';
import { PrismaService } from '../prisma/prisma.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';

@Injectable()
export class AuthService {
  constructor(private prisma: PrismaService, private jwt: JwtService) {}

  async register(dto: RegisterDto) {
    const existing = await this.prisma.user.findFirst({
      where: { OR: [{ phone: dto.phone }, ...(dto.email ? [{ email: dto.email }] : [])] },
    });
    if (existing) throw new ConflictException('رقم الهاتف أو البريد الإلكتروني مستخدم بالفعل');
    const passwordHash = await bcrypt.hash(dto.password, 12);
    const user = await this.prisma.user.create({
      data: { fullName: dto.fullName, phone: dto.phone, email: dto.email, passwordHash },
      select: { id: true, fullName: true, phone: true, email: true, role: true, createdAt: true },
    });
    return { user, accessToken: await this.jwt.signAsync({ sub: user.id, role: user.role }) };
  }

  async login(dto: LoginDto) {
    const user = await this.prisma.user.findUnique({ where: { phone: dto.phone } });
    if (!user || !user.isActive || !(await bcrypt.compare(dto.password, user.passwordHash))) {
      throw new UnauthorizedException('بيانات تسجيل الدخول غير صحيحة');
    }
    const safeUser = { id: user.id, fullName: user.fullName, phone: user.phone, email: user.email, role: user.role };
    return { user: safeUser, accessToken: await this.jwt.signAsync({ sub: user.id, role: user.role }) };
  }
}
