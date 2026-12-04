import { Body, Controller, Get, Param, Patch, Query, Req, UseGuards } from '@nestjs/common';
import { ApplicationStatus } from '@prisma/client';
import { AdminGuard } from './admin.guard';
import { AdminService } from './admin.service';
import { ReviewApplicationDto } from './dto/review-application.dto';

@Controller('admin')
@UseGuards(AdminGuard)
export class AdminController {
  constructor(private readonly admin: AdminService) {}

  @Get('applications')
  list(@Query('status') status?: ApplicationStatus) {
    return this.admin.listApplications(status);
  }

  @Patch('applications/:id/review')
  review(@Param('id') id: string, @Req() req: any, @Body() dto: ReviewApplicationDto) {
    return this.admin.review(id, req.user.sub, dto);
  }
}