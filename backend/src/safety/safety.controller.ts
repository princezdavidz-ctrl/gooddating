import { Body, Controller, Get, Post, Req, UseGuards } from '@nestjs/common';
import { AccessTokenGuard } from '../auth/access-token.guard';
import { CreateReportDto } from './dto/create-report.dto';
import { SafetyService } from './safety.service';

@Controller('safety/reports')
@UseGuards(AccessTokenGuard)
export class SafetyController {
  constructor(private readonly safety: SafetyService) {}

  @Post()
  createReport(@Req() req: any, @Body() dto: CreateReportDto) {
    return this.safety.createReport(req.user.id, dto);
  }

  @Get('mine')
  listMyReports(@Req() req: any) {
    return this.safety.listMyReports(req.user.id);
  }
}
