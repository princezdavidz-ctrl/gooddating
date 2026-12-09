import { UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { OtpPurpose } from '@prisma/client';
import * as bcrypt from 'bcryptjs';
import { PrismaService } from '../prisma/prisma.service';
import { EmailOtpService } from './email-otp.service';
import { AuthService } from './auth.service';

describe('AuthService password recovery', () => {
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
});
