import { IsEnum, IsObject } from 'class-validator';
import { ApplicationType } from '@prisma/client';

export class CreateApplicationDto {
  @IsEnum(ApplicationType)
  type!: ApplicationType;

  @IsObject()
  payload!: Record<string, unknown>;
}
