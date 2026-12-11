import { UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { AccountStatus, OtpPurpose } from '@prisma/client';
import * as bcrypt from 'bcryptjs';
import { PrismaService } from '../prisma/prisma.service';
import { EmailOtpService } from './email-otp.service';
import { AuthService } from './auth.service';

describe('AuthService password recovery and account lifecycle', () => {
  const userId = '11111111-1111-4111-8111-111111111111';
  const challengeId = '22222222-2222-4222-8222-222222222222';
  let prisma: any;
  let service: AuthService;

  beforeEach(() => {
    prisma = {
      user: {
        findUnique: jest.fn().mockResolvedValue(null),
        update: jest.fn().mockResolvedValue({}),
      },
      otpChallenge: {
        findUnique: jest.fn(),
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn(),
        update: jest.fn().mockResolvedValue({}),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
        delete: jest.fn().mockResolvedValue({}),
      },
      refreshSession: {
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
      devicePushToken: {
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
      $transaction: jest.fn().mockResolvedValue([]),
    };
    service = new AuthService(
      prisma as PrismaService,
      { signAsync: jest.fn(), decode: jest.fn() } as unknown as JwtService,
      { get: jest.fn((_key: string, fallback?: string) => fallback ?? '5'), getOrThrow: jest.fn() } as unknown as ConfigService,
      { send: jest.fn() } as unknown as EmailOtpService,
    );
  });

  it('returns a generic password-reset response for an unknown email', async () => {
    const result = await service.requestPasswordReset('unknown@example.com');
    expect(result.message).toContain('If an active account exists');
    expect(result.challengeId).toBeTruthy();
    expect(prisma.otpChallenge.create).not.toHaveBeenCalled();
  });

  it('rejects a password-reset challenge through normal OTP sign-in verification', async () => {
    prisma.otpChallenge.findUnique.mockResolvedValue({
      id: challengeId,
      purpose: OtpPurpose.PASSWORD_RESET,
      consumedAt: null,
      expiresAt: new Date(Date.now() + 60_000),
      attempts: 0,
      codeHash: await bcrypt.hash('123456', 4),
      userId,
    });
    await expect(service.verifyOtp({ challengeId, code: '123456' }))
      .rejects.toBeInstanceOf(UnauthorizedException);
  });

  it('updates the password and revokes refresh sessions after a valid reset code', async () => {
    prisma.otpChallenge.findUnique.mockResolvedValue({
      id: challengeId,
      purpose: OtpPurpose.PASSWORD_RESET,
      consumedAt: null,
      expiresAt: new Date(Date.now() + 60_000),
      attempts: 0,
      codeHash: await bcrypt.hash('123456', 4),
      userId,
    });

    await expect(service.confirmPasswordReset(challengeId, '123456', 'new-secure-password'))
      .resolves.toEqual({ message: 'Password reset successful. Sign in with your new password.' });
    expect(prisma.user.update).toHaveBeenCalledWith(expect.objectContaining({
      where: { id: userId },
      data: expect.objectContaining({ passwordHash: expect.any(String) }),
    }));
    expect(prisma.refreshSession.updateMany).toHaveBeenCalledWith(expect.objectContaining({
      where: { userId, revokedAt: null },
    }));
  });

  it('marks an account for deletion and revokes sessions, OTP challenges and push tokens', async () => {
    prisma.user.findUnique.mockResolvedValue({ id: userId, status: AccountStatus.ACTIVE, deletionRequestedAt: null });

    await expect(service.requestAccountDeletion(userId)).resolves.toEqual({
      message: 'Account deletion requested. Your sessions have been revoked.',
    });
    expect(prisma.$transaction).toHaveBeenCalledTimes(1);
    expect(prisma.user.update).toHaveBeenCalledWith(expect.objectContaining({
      where: { id: userId },
      data: expect.objectContaining({ status: AccountStatus.DELETION_REQUESTED, deletionRequestedAt: expect.any(Date) }),
    }));
    expect(prisma.refreshSession.updateMany).toHaveBeenCalledWith(expect.objectContaining({
      where: { userId, revokedAt: null },
    }));
    expect(prisma.otpChallenge.updateMany).toHaveBeenCalledWith(expect.objectContaining({
      where: { userId, consumedAt: null },
    }));
    expect(prisma.devicePushToken.updateMany).toHaveBeenCalledWith(expect.objectContaining({
      where: { userId, enabled: true },
      data: { enabled: false },
    }));
  });

  it('does not accept a deletion request for an inactive account', async () => {
    prisma.user.findUnique.mockResolvedValue({ id: userId, status: AccountStatus.DELETION_REQUESTED });
    await expect(service.requestAccountDeletion(userId)).rejects.toBeInstanceOf(UnauthorizedException);
    expect(prisma.$transaction).not.toHaveBeenCalled();
  });
});
