import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { ApplicationStatus, UserRole } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { ReviewApplicationDto } from './dto/review-application.dto';

@Injectable()
export class AdminService {
  constructor(private readonly prisma: PrismaService) {}

  listApplications(status?: ApplicationStatus) {
    return this.prisma.joinApplication.findMany({
      where: status ? { status } : {},
      orderBy: { createdAt: 'asc' },
      include: { user: { select: { id: true, fullName: true, phone: true, email: true, role: true } } },
    });
  }

  async review(applicationId: string, adminId: string, dto: ReviewApplicationDto) {
    const application = await this.prisma.joinApplication.findUnique({ where: { id: applicationId } });
    if (!application) throw new NotFoundException('طلب الانضمام غير موجود');
    if (application.status !== ApplicationStatus.PENDING && application.status !== ApplicationStatus.NEEDS_INFO) {
      throw new BadRequestException('تمت مراجعة هذا الطلب بالفعل');
    }

    return this.prisma.$transaction(async (tx) => {
      const updated = await tx.joinApplication.update({
        where: { id: applicationId },
        data: {
          status: dto.status as ApplicationStatus,
          reviewNote: dto.reviewNote?.trim() || null,
          reviewedBy: adminId,
          reviewedAt: new Date(),
        },
      });

      if (dto.status === 'APPROVED') {
        const role = application.type === 'SELLER' ? UserRole.SELLER : UserRole.DRIVER;
        await tx.user.update({
          where: { id: application.userId },
          data: { role, isActive: true },
        });
      }
      return updated;
    });
  }
}