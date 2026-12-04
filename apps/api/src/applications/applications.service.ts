import { BadRequestException, Injectable } from '@nestjs/common';
import { ApplicationStatus, ApplicationType } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { CreateApplicationDto } from './dto/create-application.dto';

@Injectable()
export class ApplicationsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(userId: string, dto: CreateApplicationDto) {
    const existing = await this.prisma.joinApplication.findFirst({
      where: {
        userId,
        type: dto.type,
        status: { in: [ApplicationStatus.PENDING, ApplicationStatus.APPROVED] },
      },
      orderBy: { createdAt: 'desc' },
    });

    if (existing?.status === ApplicationStatus.PENDING) {
      throw new BadRequestException('لديك طلب قيد المراجعة بالفعل');
    }
    if (existing?.status === ApplicationStatus.APPROVED) {
      throw new BadRequestException('تمت الموافقة على طلبك بالفعل');
    }

    return this.prisma.joinApplication.create({
      data: {
        userId,
        type: dto.type,
        payload: dto.payload,
      },
      select: {
        id: true,
        type: true,
        status: true,
        payload: true,
        createdAt: true,
      },
    });
  }

  mine(userId: string) {
    return this.prisma.joinApplication.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      select: {
        id: true,
        type: true,
        status: true,
        reviewNote: true,
        reviewedAt: true,
        createdAt: true,
        updatedAt: true,
      },
    });
  }
}
