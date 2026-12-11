import { BadRequestException, ConflictException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateReportDto } from './dto/create-report.dto';

@Injectable()
export class SafetyService {
  constructor(private readonly prisma: PrismaService) {}

  async createReport(reporterId: string, dto: CreateReportDto) {
    if (reporterId === dto.reportedUserId) {
      throw new BadRequestException('You cannot report your own account.');
    }

    const reporter = await this.prisma.user.findUnique({
      where: { id: reporterId },
      select: { status: true, emailVerifiedAt: true, phoneVerifiedAt: true },
    });
    if (!reporter || reporter.status !== 'ACTIVE' || (!reporter.emailVerifiedAt && !reporter.phoneVerifiedAt)) {
      throw new ForbiddenException('An active, verified account is required to submit a report.');
    }

    const target = await this.prisma.user.findUnique({
      where: { id: dto.reportedUserId },
      select: { id: true, status: true },
    });
    if (!target || target.status === 'DELETED') {
      throw new NotFoundException('Member not found.');
    }

    const existing = await this.prisma.memberReport.findFirst({
      where: {
        reporterId,
        reportedUserId: dto.reportedUserId,
        status: { in: ['OPEN', 'UNDER_REVIEW'] },
      },
      select: { id: true },
    });
    if (existing) {
      throw new ConflictException('You already have an active report for this member.');
    }

    return this.prisma.memberReport.create({
      data: {
        reporterId,
        reportedUserId: dto.reportedUserId,
        reason: dto.reason,
        details: dto.details?.trim() || null,
      },
      select: { id: true, reason: true, status: true, createdAt: true },
    });
  }

  async listMyReports(reporterId: string) {
    return this.prisma.memberReport.findMany({
      where: { reporterId },
      orderBy: { createdAt: 'desc' },
      select: { id: true, reportedUserId: true, reason: true, details: true, status: true, createdAt: true },
    });
  }
}
