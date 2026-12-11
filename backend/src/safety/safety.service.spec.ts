import { BadRequestException, ConflictException, ForbiddenException, NotFoundException } from '@nestjs/common';
import { ReportReason } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { SafetyService } from './safety.service';

describe('SafetyService', () => {
  const reporterId = '11111111-1111-4111-8111-111111111111';
  const reportedUserId = '22222222-2222-4222-8222-222222222222';
  let prisma: any;
  let service: SafetyService;

  beforeEach(() => {
    prisma = {
      user: {
        findUnique: jest.fn()
          .mockResolvedValueOnce({ status: 'ACTIVE', emailVerifiedAt: new Date(), phoneVerifiedAt: null })
          .mockResolvedValueOnce({ id: reportedUserId, status: 'ACTIVE' }),
      },
      memberReport: {
        findFirst: jest.fn().mockResolvedValue(null),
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
});
