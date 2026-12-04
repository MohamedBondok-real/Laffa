import { CanActivate, ExecutionContext, ForbiddenException, Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';

@Injectable()
export class AdminGuard implements CanActivate {
  constructor(private readonly jwt: JwtService) {}
  async canActivate(context: ExecutionContext): Promise<boolean> {
    const req = context.switchToHttp().getRequest();
    const header = req.headers.authorization as string | undefined;
    if (!header?.startsWith('Bearer ')) throw new UnauthorizedException('يجب تسجيل الدخول أولاً');
    try {
      req.user = await this.jwt.verifyAsync(header.slice(7).trim());
    } catch {
      throw new UnauthorizedException('جلسة الدخول غير صالحة');
    }
    if (req.user.role !== 'ADMIN') throw new ForbiddenException('هذه الصفحة مخصصة للإدارة فقط');
    return true;
  }
}