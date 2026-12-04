import { IsEnum, IsObject } from 'class-validator';
import { ApplicationType, Prisma } from '@prisma/client';

export class CreateApplicationDto {
  @IsEnum(ApplicationType)
  type!: ApplicationType;

  @IsObject()
  payload!: Prisma.InputJsonObject;
}
