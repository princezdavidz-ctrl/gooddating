import { AccountStatus, OtpPurpose } from '@prisma/client';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';
import { PrismaService } from '../prisma/prisma.service';
import { EmailOtpService } from './email-otp.service';
import { AuthService } from './auth.service';

describe('AuthService registration, sign-in and OTP flow', () => {
  const userId = '11111111-1111-4111-8111-111111111111';
  const challengeId = '22222222-2222-4222-8222-222222222222';
  let prisma: any;
  let jwt: any;
  let emailOtp: any;
  let service: AuthService;

  beforeEach(() => {
    prisma = {
      user: {
        findUnique: jest.fn(),
        create: jest.fn().mockResolvedValue({ id: userId }),
        delete: jest.fn(),
        update: jest.fn().mockResolvedValue({}),
      },
      otpChallenge: {
        create: jest.fn().mockResolvedValue({ id: challengeId }),
        findUnique: jest.fn(),
        update: jest.fn().mockResolvedValue({}),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
      userSettings: { upsert: jest.fn().mockResolvedValue({}) },
      refreshSession: { create: jest.fn().mockResolvedValue({}) },
      $transaction: jest.fn().mockResolvedValue([]),
    };
    jwt = {
      signAsync: jest.fn()
        .mockResolvedValueOnce('access-token')
        .mockResolvedValueOnce('refresh-token'),
      decode: jest.fn().mockReturnValue({ exp: Math.floor(Date.now() / 1000) + 3600 }),
    };
    emailOtp = { send: jest.fn().mockResolvedValue(undefined) };
    const values: Record<string, string> = {
      NODE_ENV: 'test',
      OTP_STATIC_CODE: '11112',
      OTP_TTL_MINUTES: '10',
      JWT_REFRESH_SECRET: 'test-refresh-secret',
      JWT_REFRESH_TTL_DAYS: '30',
      JWT_ACCESS_TTL: '15m',
    };
    const config = {
      get: jest.fn((key: string, fallback?: string) => values[key] ?? fallback),
      getOrThrow: jest.fn((key: string) => values[key]),
    };
    service = new AuthService(
      prisma as PrismaService,
      jwt as JwtService,
      config as unknown as ConfigService,
      emailOtp as EmailOtpService,
    );
  });

  it('registers an adult account and stores the fixed development OTP without SMTP', async () => {
    prisma.user.findUnique.mockResolvedValue(null);
    const result = await service.register({
      email: 'Member@Example.com',
      password: 'a-strong-password',
      dateOfBirth: '1990-01-01',
      termsAccepted: true,
      privacyAccepted: true,
    });

    expect(result.challengeId).toBe(challengeId);
    expect(prisma.user.create).toHaveBeenCalledWith(expect.objectContaining({
      data: expect.objectContaining({ email: 'member@example.com', status: AccountStatus.PENDING }),
    }));
    const storedHash = prisma.otpChallenge.create.mock.calls[0][0].data.codeHash;
    await expect(bcrypt.compare('11112', storedHash)).resolves.toBe(true);
    expect(emailOtp.send).not.toHaveBeenCalled();
  });

  it('rejects sign-in until the account email has been verified', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: userId,
      passwordHash: await bcrypt.hash('a-strong-password', 4),
      status: AccountStatus.PENDING,
      emailVerifiedAt: null,
    });

    await expect(service.login({ email: 'member@example.com', password: 'a-strong-password' }))
      .rejects.toThrow('Verify your email before signing in.');
    expect(prisma.otpChallenge.create).not.toHaveBeenCalled();
  });

  it('issues the fixed development OTP after valid sign-in credentials', async () => {
    prisma.user.findUnique.mockResolvedValue({
      id: userId,
      passwordHash: await bcrypt.hash('a-strong-password', 4),
      status: AccountStatus.ACTIVE,
      emailVerifiedAt: new Date(),
    });

    const result = await service.login({ email: 'member@example.com', password: 'a-strong-password' });
    expect(result.challengeId).toBe(challengeId);
    expect(prisma.otpChallenge.create.mock.calls[0][0].data.purpose).toBe(OtpPurpose.LOGIN);
    await expect(bcrypt.compare('11112', prisma.otpChallenge.create.mock.calls[0][0].data.codeHash)).resolves.toBe(true);
    expect(emailOtp.send).not.toHaveBeenCalled();
  });

  it('verifies the development OTP and creates an authenticated session', async () => {
    prisma.otpChallenge.findUnique.mockResolvedValue({
      id: challengeId,
      userId,
      destination: 'member@example.com',
      purpose: OtpPurpose.VERIFY_EMAIL,
      codeHash: await bcrypt.hash('11112', 4),
      attempts: 0,
      consumedAt: null,
      expiresAt: new Date(Date.now() + 60_000),
    });

    const result = await service.verifyOtp({ challengeId, code: '11112' });
    expect(result).toEqual({
      tokenType: 'Bearer',
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
      expiresIn: '15m',
    });
    expect(prisma.$transaction).toHaveBeenCalledTimes(1);
    expect(prisma.userSettings.upsert).toHaveBeenCalled();
    expect(prisma.refreshSession.create).toHaveBeenCalledWith(expect.objectContaining({
      data: expect.objectContaining({ userId, tokenHash: expect.any(String) }),
    }));
  });

  it('rejects an incorrect OTP and increments the attempt counter', async () => {
    prisma.otpChallenge.findUnique.mockResolvedValue({
      id: challengeId,
      userId,
      destination: 'member@example.com',
      purpose: OtpPurpose.VERIFY_EMAIL,
      codeHash: await bcrypt.hash('11112', 4),
      attempts: 0,
      consumedAt: null,
      expiresAt: new Date(Date.now() + 60_000),
    });

    await expect(service.verifyOtp({ challengeId, code: '00000' }))
      .rejects.toThrow('Verification code is incorrect.');
    expect(prisma.otpChallenge.update).toHaveBeenCalledWith(expect.objectContaining({
      where: { id: challengeId },
      data: { attempts: { increment: 1 } },
    }));
  });
});
