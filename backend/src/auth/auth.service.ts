import {
  BadRequestException, ConflictException, ForbiddenException, HttpException, HttpStatus, Injectable, UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { AccountStatus, OtpPurpose } from '@prisma/client';
import { randomInt, randomUUID, createHash } from 'crypto';
import * as bcrypt from 'bcryptjs';
import { PrismaService } from '../prisma/prisma.service';
import { EmailOtpService } from './email-otp.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import { VerifyOtpDto } from './dto/verify-otp.dto';

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwt: JwtService,
    private readonly config: ConfigService,
    private readonly emailOtp: EmailOtpService,
  ) {}

  private hash(value: string): string {
    return createHash('sha256').update(value).digest('hex');
  }

  private isAdult(date: Date): boolean {
    const now = new Date();
    let age = now.getFullYear() - date.getFullYear();
    const birthdayPending = now.getMonth() < date.getMonth()
      || (now.getMonth() === date.getMonth() && now.getDate() < date.getDate());
    if (birthdayPending) age -= 1;
    return !Number.isNaN(date.getTime()) && age >= 18 && date <= now;
  }

  private async issueOtp(userId: string, email: string, purpose: OtpPurpose) {
    const configuredStaticCode = this.config.get<string>('OTP_STATIC_CODE');
    const useStaticCode = this.config.get<string>('NODE_ENV', 'development') !== 'production'
      && /^\d{5,6}$/.test(configuredStaticCode ?? '');
    const code = useStaticCode ? configuredStaticCode! : randomInt(0, 1_000_000).toString().padStart(6, '0');
    const ttl = Number(this.config.get<string>('OTP_TTL_MINUTES', '10'));
    const challenge = await this.prisma.otpChallenge.create({
      data: {
        userId, destination: email.toLowerCase(), purpose, codeHash: await bcrypt.hash(code, 10),
        expiresAt: new Date(Date.now() + ttl * 60_000),
      },
    });
    try {
      if (!useStaticCode) await this.emailOtp.send(email, code);
    } catch (error) {
      await this.prisma.otpChallenge.delete({ where: { id: challenge.id } });
      throw error;
    }
    return { challengeId: challenge.id, expiresInSeconds: ttl * 60, destination: email };
  }

  async register(dto: RegisterDto) {
    if (dto.termsAccepted !== true || dto.privacyAccepted !== true) {
      throw new BadRequestException('You must accept the Terms of Service and Privacy Policy.');
    }
    const email = dto.email.trim().toLowerCase();
    const dob = new Date(dto.dateOfBirth);
    if (!this.isAdult(dob)) throw new ForbiddenException('Covenant is available to adults aged 18 and above.');
    const existing = await this.prisma.user.findUnique({ where: { email } });
    if (existing) throw new ConflictException('An account already exists for this email.');
    const passwordHash = await bcrypt.hash(dto.password, 12);
    const user = await this.prisma.user.create({
      data: {
        email,
        passwordHash,
        dateOfBirth: dob,
        status: AccountStatus.PENDING,
        termsAcceptedAt: new Date(),
        privacyAcceptedAt: new Date(),
        termsVersion: this.config.get<string>('TERMS_VERSION', 'v1'),
        privacyVersion: this.config.get<string>('PRIVACY_VERSION', 'v1'),
      },
    });
    try {
      const verification = await this.issueOtp(user.id, email, OtpPurpose.VERIFY_EMAIL);
      return { message: 'Verification code sent.', ...verification };
    } catch (error) {
      await this.prisma.user.delete({ where: { id: user.id } });
      throw error;
    }
  }

  async login(dto: LoginDto) {
    const email = dto.email.trim().toLowerCase();
    const user = await this.prisma.user.findUnique({ where: { email } });
    if (!user?.passwordHash || !(await bcrypt.compare(dto.password, user.passwordHash))) {
      throw new UnauthorizedException('Email or password is incorrect.');
    }
    if (user.status !== AccountStatus.ACTIVE || !user.emailVerifiedAt) {
      throw new ForbiddenException('Verify your email before signing in.');
    }
    return { message: 'Verification code sent.', ...(await this.issueOtp(user.id, email, OtpPurpose.LOGIN)) };
  }

  async resendOtp(challengeId: string) {
    const previous = await this.prisma.otpChallenge.findUnique({
      where: { id: challengeId },
      include: { user: true },
    });
    if (!previous || previous.consumedAt || (previous.user.status !== AccountStatus.ACTIVE && previous.user.status !== AccountStatus.PENDING)) {
      throw new UnauthorizedException('This verification request is no longer available.');
    }
    const cooldownMs = Number(this.config.get<string>('OTP_RESEND_COOLDOWN_SECONDS', '60')) * 1000;
    if (Date.now() - previous.createdAt.getTime() < cooldownMs) {
      throw new HttpException('Please wait before requesting another verification code.', HttpStatus.TOO_MANY_REQUESTS);
    }
    await this.prisma.otpChallenge.updateMany({
      where: { userId: previous.userId, consumedAt: null },
      data: { consumedAt: new Date() },
    });
    return {
      message: 'A new verification code has been sent.',
      ...(await this.issueOtp(previous.userId, previous.destination, previous.purpose)),
    };
  }

  async requestPasswordReset(emailInput: string) {
    const email = emailInput.trim().toLowerCase();
    const user = await this.prisma.user.findUnique({ where: { email } });
    let challengeId: string = randomUUID();
    if (user && user.status === AccountStatus.ACTIVE && user.emailVerifiedAt) {
      try {
        const cooldownMs = Number(this.config.get<string>('OTP_RESEND_COOLDOWN_SECONDS', '60')) * 1000;
        const recent = await this.prisma.otpChallenge.findFirst({
          where: { userId: user.id, purpose: OtpPurpose.PASSWORD_RESET, consumedAt: null },
          orderBy: { createdAt: 'desc' },
          select: { id: true, createdAt: true },
        });
        if (recent && Date.now() - recent.createdAt.getTime() < cooldownMs) {
          challengeId = recent.id;
        } else {
          await this.prisma.otpChallenge.updateMany({
            where: { userId: user.id, purpose: OtpPurpose.PASSWORD_RESET, consumedAt: null },
            data: { consumedAt: new Date() },
          });
          const challenge = await this.issueOtp(user.id, email, OtpPurpose.PASSWORD_RESET);
          challengeId = challenge.challengeId;
        }
      } catch {
        // Keep the response generic so account existence is not disclosed.
      }
    }
    return {
      message: 'If an active account exists for this email, a password reset code has been sent.',
      challengeId,
    };
  }

  async confirmPasswordReset(challengeId: string, code: string, newPassword: string) {
    const challenge = await this.prisma.otpChallenge.findUnique({ where: { id: challengeId } });
    if (!challenge || challenge.purpose !== OtpPurpose.PASSWORD_RESET || challenge.consumedAt || challenge.expiresAt <= new Date()) {
      throw new UnauthorizedException('Password reset code is invalid or expired.');
    }
    const maxAttempts = Number(this.config.get<string>('OTP_MAX_ATTEMPTS', '5'));
    if (challenge.attempts >= maxAttempts) throw new UnauthorizedException('Too many verification attempts.');
    const matches = await bcrypt.compare(code, challenge.codeHash);
    if (!matches) {
      await this.prisma.otpChallenge.update({ where: { id: challenge.id }, data: { attempts: { increment: 1 } } });
      throw new UnauthorizedException('Password reset code is incorrect.');
    }
    const passwordHash = await bcrypt.hash(newPassword, 12);
    const now = new Date();
    await this.prisma.$transaction([
      this.prisma.otpChallenge.update({ where: { id: challenge.id }, data: { consumedAt: now } }),
      this.prisma.otpChallenge.updateMany({
        where: { userId: challenge.userId, consumedAt: null },
        data: { consumedAt: now },
      }),
      this.prisma.user.update({ where: { id: challenge.userId }, data: { passwordHash } }),
      this.prisma.refreshSession.updateMany({
        where: { userId: challenge.userId, revokedAt: null },
        data: { revokedAt: now },
      }),
    ]);
    return { message: 'Password reset successful. Sign in with your new password.' };
  }

  async verifyOtp(dto: VerifyOtpDto) {
    const challenge = await this.prisma.otpChallenge.findUnique({ where: { id: dto.challengeId } });
    if (!challenge || challenge.purpose === OtpPurpose.PASSWORD_RESET || challenge.consumedAt || challenge.expiresAt <= new Date()) {
      throw new UnauthorizedException('Verification code is invalid or expired.');
    }
    const maxAttempts = Number(this.config.get<string>('OTP_MAX_ATTEMPTS', '5'));
    if (challenge.attempts >= maxAttempts) throw new UnauthorizedException('Too many verification attempts.');
    const matches = await bcrypt.compare(dto.code, challenge.codeHash);
    if (!matches) {
      await this.prisma.otpChallenge.update({ where: { id: challenge.id }, data: { attempts: { increment: 1 } } });
      throw new UnauthorizedException('Verification code is incorrect.');
    }
    await this.prisma.$transaction([
      this.prisma.otpChallenge.update({ where: { id: challenge.id }, data: { consumedAt: new Date() } }),
      this.prisma.otpChallenge.updateMany({
        where: { userId: challenge.userId, id: { not: challenge.id }, consumedAt: null },
        data: { consumedAt: new Date() },
      }),
      this.prisma.user.update({
        where: { id: challenge.userId },
        data: { emailVerifiedAt: new Date(), status: AccountStatus.ACTIVE },
      }),
      this.prisma.userSettings.upsert({
        where: { userId: challenge.userId },
        create: { userId: challenge.userId },
        update: {},
      }),
    ]);
    return this.createSession(challenge.userId, challenge.destination);
  }

  private async createSession(userId: string, email: string) {
    const accessToken = await this.jwt.signAsync({ sub: userId, email, type: 'access' });
    const refreshSecret = this.config.getOrThrow<string>('JWT_REFRESH_SECRET');
    const refreshToken = await this.jwt.signAsync(
      { sub: userId, type: 'refresh', jti: randomUUID() },
      { secret: refreshSecret, expiresIn: Number(this.config.get<string>('JWT_REFRESH_TTL_DAYS', '30')) * 86400 },
    );
    const payload = this.jwt.decode(refreshToken) as { exp: number };
    await this.prisma.refreshSession.create({
      data: { userId, tokenHash: this.hash(refreshToken), expiresAt: new Date(payload.exp * 1000) },
    });
    return { tokenType: 'Bearer', accessToken, refreshToken, expiresIn: this.config.get<string>('JWT_ACCESS_TTL', '15m') };
  }

  async refresh(token: string) {
    let payload: any;
    try {
      payload = await this.jwt.verifyAsync(token, { secret: this.config.getOrThrow<string>('JWT_REFRESH_SECRET') });
    } catch {
      throw new UnauthorizedException('Invalid or expired refresh token.');
    }
    if (payload.type !== 'refresh' || typeof payload.sub !== 'string') throw new UnauthorizedException('Invalid refresh token.');
    const tokenHash = this.hash(token);
    const session = await this.prisma.refreshSession.findUnique({ where: { tokenHash }, include: { user: true } });
    if (!session || session.revokedAt || session.expiresAt <= new Date() || session.user.status !== AccountStatus.ACTIVE) {
      throw new UnauthorizedException('Refresh session is no longer valid.');
    }
    const rotation = await this.prisma.refreshSession.updateMany({
      where: { id: session.id, revokedAt: null, expiresAt: { gt: new Date() } },
      data: { revokedAt: new Date() },
    });
    if (rotation.count !== 1) throw new UnauthorizedException('Refresh token has already been used.');
    return this.createSession(session.userId, session.user.email ?? '');
  }

  async logout(userId: string, token: string) {
    const tokenHash = this.hash(token);
    await this.prisma.refreshSession.updateMany({
      where: { userId, tokenHash, revokedAt: null },
      data: { revokedAt: new Date() },
    });
  }

  async requestAccountDeletion(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, status: true, deletionRequestedAt: true },
    });
    if (!user || user.status !== AccountStatus.ACTIVE) {
      throw new UnauthorizedException('This account is not active.');
    }
    const now = new Date();
    await this.prisma.$transaction([
      this.prisma.user.update({
        where: { id: userId },
        data: { status: AccountStatus.DELETION_REQUESTED, deletionRequestedAt: now },
      }),
      this.prisma.refreshSession.updateMany({
        where: { userId, revokedAt: null },
        data: { revokedAt: now },
      }),
      this.prisma.otpChallenge.updateMany({
        where: { userId, consumedAt: null },
        data: { consumedAt: now },
      }),
      this.prisma.devicePushToken.updateMany({
        where: { userId, enabled: true },
        data: { enabled: false },
      }),
    ]);
    return { message: 'Account deletion requested. Your sessions have been revoked.' };
  }

  async me(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, email: true, status: true, dateOfBirth: true, emailVerifiedAt: true, createdAt: true },
    });
    if (!user || user.status !== AccountStatus.ACTIVE) throw new UnauthorizedException();
    return user;
  }
}
