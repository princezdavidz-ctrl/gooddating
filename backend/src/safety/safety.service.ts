import { BadRequestException, ConflictException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateReportDto } from './dto/create-report.dto';

@Injectable()
export class SafetyService {
  constructor(private readonly prisma: PrismaService) {}

  private assertModerator(userId: string) {
    const moderatorIds = (process.env.COVENANT_MODERATOR_USER_IDS ?? '')
      .split(',')
      .map((id) => id.trim())
      .filter(Boolean);
    if (!moderatorIds.includes(userId)) {
      throw new ForbiddenException('Moderator access is required.');
    }
  }

  async listModerationQueue(userId: string, limit = 50) {
    this.assertModerator(userId);
    return this.prisma.memberReport.findMany({
      where: { status: { in: ['OPEN', 'UNDER_REVIEW'] } },
      orderBy: { createdAt: 'asc' },
      take: Math.min(Math.max(limit, 1), 100),
      select: {
        id: true,
        reason: true,
        details: true,
        status: true,
        createdAt: true,
        reporter: { select: { id: true, profile: { select: { fullName: true } } } },
        reportedUser: { select: { id: true, status: true, profile: { select: { fullName: true } } } },
      },
    });
  }

  async listReportModerationHistory(userId: string, reportId: string) {
    this.assertModerator(userId);
    const report = await this.prisma.memberReport.findUnique({ where: { id: reportId }, select: { id: true } });
    if (!report) throw new NotFoundException('Report not found.');
    return this.prisma.reportModerationEvent.findMany({
      where: { reportId },
      orderBy: { createdAt: 'asc' },
      select: {
        id: true, previousStatus: true, newStatus: true, createdAt: true,
        moderator: { select: { id: true, profile: { select: { fullName: true } } } },
      },
    });
  }

  async updateReportStatus(userId: string, reportId: string, status: 'UNDER_REVIEW' | 'RESOLVED' | 'DISMISSED') {
    this.assertModerator(userId);
    return this.prisma.$transaction(async (tx) => {
      const report = await tx.memberReport.findUnique({
        where: { id: reportId },
        select: { id: true, status: true },
      });
      if (!report) throw new NotFoundException('Report not found.');
      if (report.status === 'RESOLVED' || report.status === 'DISMISSED') {
        throw new ConflictException('This report has already been closed.');
      }
      if (status === report.status) {
        throw new BadRequestException('The report already has this status.');
      }

      const update = await tx.memberReport.updateMany({
        where: { id: reportId, status: report.status },
        data: { status },
      });
      if (update.count !== 1) {
        throw new ConflictException('The report changed while this moderation action was being processed.');
      }

      await tx.reportModerationEvent.create({
        data: {
          reportId,
          moderatorId: userId,
          previousStatus: report.status,
          newStatus: status,
        },
      });

      return tx.memberReport.findUnique({
        where: { id: reportId },
        select: { id: true, status: true, updatedAt: true },
      });
    });
  }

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
