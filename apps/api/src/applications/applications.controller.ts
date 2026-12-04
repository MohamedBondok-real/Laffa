import { Body, Controller, Get, Post, Req, UseGuards } from '@nestjs/common';
import { ApplicationsService } from './applications.service';
import { CreateApplicationDto } from './dto/create-application.dto';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';

@Controller('applications')
@UseGuards(JwtAuthGuard)
export class ApplicationsController {
  constructor(private service: ApplicationsService) {}
  @Post() create(@Req() req: any, @Body() dto: CreateApplicationDto) {
    return this.service.create(req.user.sub, dto);
  }
  @Get('mine') mine(@Req() req: any) { return this.service.mine(req.user.sub); }
}
