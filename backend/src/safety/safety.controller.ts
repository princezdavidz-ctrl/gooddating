import { Body, Controller, Get, Param, Patch, Post, Query, Req, UseGuards } from '@nestjs/common';
import { AccessTokenGuard } from '../auth/access-token.guard';
import { CreateReportDto } from './dto/create-report.dto';
import { UpdateReportStatusDto } from './dto/update-report-status.dto';
import { SafetyService } from './safety.service';

@Controller('safety')
@UseGuards(AccessTokenGuard)
export class SafetyController {
  constructor(private readonly safety: SafetyService) {}

  @Post('reports')
  createReport(@Req() req: any, @Body() dto: CreateReportDto) {
    return this.safety.createReport(req.user.id, dto);
  }

  @Get('reports/mine')
  listMyReports(@Req() req: any) {
    return this.safety.listMyReports(req.user.id);
  }

  @Get('moderation/queue')
  listModerationQueue(@Req() req: any, @Query('limit') limit?: string) {
    const parsedLimit = limit ? Number.parseInt(limit, 10) : 50;
    return this.safety.listModerationQueue(req.user.id, Number.isFinite(parsedLimit) ? parsedLimit : 50);
  }

  @Get('moderation/reports/:reportId/history')
  listReportModerationHistory(@Req() req: any, @Param('reportId') reportId: string) {
    return this.safety.listReportModerationHistory(req.user.id, reportId);
  }

  @Patch('moderation/reports/:reportId/status')
  updateReportStatus(
    @Req() req: any,
    @Param('reportId') reportId: string,
    @Body() dto: UpdateReportStatusDto,
  ) {
    return this.safety.updateReportStatus(req.user.id, reportId, dto.status);
  }
}
