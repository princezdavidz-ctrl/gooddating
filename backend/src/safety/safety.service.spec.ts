import { BadRequestException, ConflictException, ForbiddenException, NotFoundException } from '@nestjs/common';
import { ReportReason } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { SafetyService } from './safety.service';

describe('SafetyService', () => {
  const reporterId = '11111111-1111-4111-8111-111111111111';
  const reportedUserId = '22222222-2222-4222-8222-222222222222';
  const moderatorId = '33333333-3333-4333-8333-333333333333';
  let prisma: any;
  let service: SafetyService;
  const originalModeratorIds = process.env.COVENANT_MODERATOR_USER_IDS;

  beforeEach(() => {
    process.env.COVENANT_MODERATOR_USER_IDS = moderatorId;
    prisma = {
      user: {
        findUnique: jest.fn()
          .mockResolvedValueOnce({ status: 'ACTIVE', emailVerifiedAt: new Date(), phoneVerifiedAt: null })
          .mockResolvedValueOnce({ id: reportedUserId, status: 'ACTIVE' }),
      },
      $transaction: jest.fn((callback: any) => callback(prisma)),
      reportModerationEvent: { findMany: jest.fn().mockResolvedValue([]), create: jest.fn().mockResolvedValue({ id: 'event-1' }) },
      memberReport: {
        findFirst: jest.fn().mockResolvedValue(null),
        findUnique: jest.fn(),
        update: jest.fn().mockResolvedValue({ id: 'report-1', status: 'UNDER_REVIEW', updatedAt: new Date() }),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        create: jest.fn().mockResolvedValue({
          id: 'report-1',
          reason: ReportReason.HARASSMENT,
          status: 'OPEN',
          createdAt: new Date(),
        }),
        findMany: jest.fn().mockResolvedValue([]),
      },
    };
    service = new SafetyService(prisma as PrismaService);
  });

  afterAll(() => {
    if (originalModeratorIds === undefined) delete process.env.COVENANT_MODERATOR_USER_IDS;
    else process.env.COVENANT_MODERATOR_USER_IDS = originalModeratorIds;
  });

  it('stores a verified member report with normalized details', async () => {
    const result = await service.createReport(reporterId, {
      reportedUserId,
      reason: ReportReason.HARASSMENT,
      details: '  Repeated unwanted messages  ',
    });
    expect(result.status).toBe('OPEN');
    expect(prisma.memberReport.findFirst).toHaveBeenCalledWith({
      where: { reporterId, reportedUserId, status: { in: ['OPEN', 'UNDER_REVIEW'] } },
      select: { id: true },
    });
    expect(prisma.memberReport.create).toHaveBeenCalledWith(expect.objectContaining({
      data: {
        reporterId,
        reportedUserId,
        reason: ReportReason.HARASSMENT,
        details: 'Repeated unwanted messages',
      },
    }));
  });

  it('rejects duplicate active reports for the same member', async () => {
    prisma.memberReport.findFirst.mockResolvedValueOnce({ id: 'existing-report' });
    await expect(service.createReport(reporterId, {
      reportedUserId,
      reason: ReportReason.OTHER,
    })).rejects.toBeInstanceOf(ConflictException);
    expect(prisma.memberReport.create).not.toHaveBeenCalled();
  });

  it('rejects self-reporting', async () => {
    await expect(service.createReport(reporterId, {
      reportedUserId: reporterId,
      reason: ReportReason.OTHER,
    })).rejects.toBeInstanceOf(BadRequestException);
  });

  it('requires an active verified reporter', async () => {
    prisma.user.findUnique.mockReset().mockResolvedValueOnce({
      status: 'ACTIVE',
      emailVerifiedAt: null,
      phoneVerifiedAt: null,
    });
    await expect(service.createReport(reporterId, {
      reportedUserId,
      reason: ReportReason.OTHER,
    })).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('rejects reports about missing members', async () => {
    prisma.user.findUnique.mockReset()
      .mockResolvedValueOnce({ status: 'ACTIVE', emailVerifiedAt: new Date(), phoneVerifiedAt: null })
      .mockResolvedValueOnce(null);
    await expect(service.createReport(reporterId, {
      reportedUserId,
      reason: ReportReason.FAKE_PROFILE,
    })).rejects.toBeInstanceOf(NotFoundException);
  });

  it('denies moderation queue access to non-moderators', async () => {
    await expect(service.listModerationQueue(reporterId)).rejects.toBeInstanceOf(ForbiddenException);
    expect(prisma.memberReport.findMany).not.toHaveBeenCalled();
  });

  it('returns only open and in-review reports to moderators', async () => {
    await service.listModerationQueue(moderatorId, 500);
    expect(prisma.memberReport.findMany).toHaveBeenCalledWith(expect.objectContaining({
      where: { status: { in: ['OPEN', 'UNDER_REVIEW'] } },
      take: 100,
      orderBy: { createdAt: 'asc' },
    }));
  });

  it('records an atomic audit event when a moderator changes report status', async () => {
    prisma.memberReport.findUnique
      .mockResolvedValueOnce({ id: 'report-1', status: 'OPEN' })
      .mockResolvedValueOnce({ id: 'report-1', status: 'UNDER_REVIEW', updatedAt: new Date() });
    await service.updateReportStatus(moderatorId, 'report-1', 'UNDER_REVIEW');
    expect(prisma.$transaction).toHaveBeenCalled();
    expect(prisma.memberReport.updateMany).toHaveBeenCalledWith({
      where: { id: 'report-1', status: 'OPEN' },
      data: { status: 'UNDER_REVIEW' },
    });
    expect(prisma.reportModerationEvent.create).toHaveBeenCalledWith({
      data: {
        reportId: 'report-1',
        moderatorId,
        previousStatus: 'OPEN',
        newStatus: 'UNDER_REVIEW',
      },
    });
  });

  it('returns moderation history to moderators only', async () => {
    prisma.memberReport.findUnique.mockResolvedValue({ id: 'report-1' });
    await service.listReportModerationHistory(moderatorId, 'report-1');
    expect(prisma.reportModerationEvent.findMany).toHaveBeenCalledWith(expect.objectContaining({
      where: { reportId: 'report-1' },
      orderBy: { createdAt: 'asc' },
    }));
    await expect(service.listReportModerationHistory(reporterId, 'report-1')).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('prevents moderators from changing a closed report', async () => {
    prisma.memberReport.findUnique.mockResolvedValue({ id: 'report-1', status: 'RESOLVED' });
    await expect(service.updateReportStatus(moderatorId, 'report-1', 'UNDER_REVIEW'))
      .rejects.toBeInstanceOf(ConflictException);
    expect(prisma.memberReport.update).not.toHaveBeenCalled();
  });
});
