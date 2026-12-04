import { IsIn, IsOptional, IsString, MaxLength } from 'class-validator';

export class ReviewApplicationDto {
  @IsIn(['APPROVED', 'REJECTED', 'NEEDS_INFO'])
  status!: 'APPROVED' | 'REJECTED' | 'NEEDS_INFO';

  @IsOptional()
  @IsString()
  @MaxLength(1000)
  reviewNote?: string;
}